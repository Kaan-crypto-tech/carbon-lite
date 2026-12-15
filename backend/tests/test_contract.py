import pytest
from pydantic import HttpUrl, SecretStr

from app import export_openapi
from app.core.config import Environment, Settings
from app.main import create_app


def test_committed_contract_matches_the_code() -> None:
    assert export_openapi.main(["--check"]) == 0


def test_outdated_contract_is_reported(
    monkeypatch: pytest.MonkeyPatch, tmp_path_factory: pytest.TempPathFactory
) -> None:
    path = tmp_path_factory.mktemp("contract") / "openapi.json"
    monkeypatch.setattr(export_openapi, "CONTRACT_PATH", path)

    assert export_openapi.main(["--check"]) == 1
    assert export_openapi.main([]) == 0
    assert export_openapi.main(["--check"]) == 0


@pytest.mark.parametrize(
    ("environment", "visible"), [(Environment.PRODUCTION, False), (Environment.DEVELOPMENT, True)]
)
def test_interactive_documentation_is_off_in_production(
    environment: Environment, visible: bool
) -> None:
    url = SecretStr("postgresql://unused.invalid/unused")
    app = create_app(
        Settings(
            environment=environment,
            database_url=url,
            supabase_url=HttpUrl("https://unused.invalid"),
        )
    )

    assert bool(app.docs_url) is visible
    assert bool(app.openapi_url) is visible
