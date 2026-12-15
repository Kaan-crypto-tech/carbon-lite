"""Runtime settings, read from environment variables and validated at startup."""

from enum import StrEnum
from pathlib import Path

from pydantic import SecretStr, field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

_REPOSITORY_ROOT = Path(__file__).parents[3]


class Environment(StrEnum):
    DEVELOPMENT = "development"
    TEST = "test"
    PRODUCTION = "production"


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_prefix="CARBONLITE_",
        env_file=_REPOSITORY_ROOT / ".env",
        env_ignore_empty=True,
        extra="ignore",
        frozen=True,
        # A validation error must not print a rejected value: it may be a secret.
        hide_input_in_errors=True,
    )

    environment: Environment
    database_url: SecretStr

    @field_validator("database_url")
    @classmethod
    def _require_postgresql(cls, value: SecretStr) -> SecretStr:
        if not value.get_secret_value().startswith(("postgresql://", "postgres://")):
            raise ValueError("must be a postgresql:// connection URL")
        return value
