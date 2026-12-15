from pathlib import Path

import pytest
from pydantic import ValidationError

from app.core.config import Environment, Settings

SECRET = "synthetic-password"  # noqa: S105 - test value


@pytest.fixture(autouse=True)
def isolated_environment(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setitem(Settings.model_config, "env_file", None)
    monkeypatch.delenv("CARBONLITE_ENVIRONMENT", raising=False)
    monkeypatch.delenv("CARBONLITE_DATABASE_URL", raising=False)


def load() -> Settings:
    return Settings()  # type: ignore[call-arg]


def test_reads_settings_from_the_environment(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("CARBONLITE_ENVIRONMENT", "production")
    monkeypatch.setenv("CARBONLITE_DATABASE_URL", f"postgresql://user:{SECRET}@db/app")

    settings = load()

    assert settings.environment is Environment.PRODUCTION
    assert SECRET not in repr(settings)


def test_missing_settings_stop_startup() -> None:
    with pytest.raises(ValidationError) as error:
        load()

    assert {item["loc"][0] for item in error.value.errors()} == {"environment", "database_url"}


@pytest.mark.parametrize(
    ("environment", "url"),
    [
        ("staging", f"postgresql://user:{SECRET}@db/app"),
        ("test", f"mysql://user:{SECRET}@db/app"),
        ("test", ""),
    ],
)
def test_invalid_settings_stop_startup_without_revealing_values(
    monkeypatch: pytest.MonkeyPatch, environment: str, url: str
) -> None:
    monkeypatch.setenv("CARBONLITE_ENVIRONMENT", environment)
    monkeypatch.setenv("CARBONLITE_DATABASE_URL", url)

    with pytest.raises(ValidationError) as error:
        load()

    assert SECRET not in str(error.value)


def test_example_file_is_valid(monkeypatch: pytest.MonkeyPatch) -> None:
    example = Path(__file__).parents[2] / ".env.example"
    monkeypatch.setitem(Settings.model_config, "env_file", example)

    assert load().environment is Environment.DEVELOPMENT
