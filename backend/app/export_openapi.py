"""Write the OpenAPI contract, or verify it: python -m app.export_openapi [--check]."""

import json
import sys
from pathlib import Path

from pydantic import HttpUrl, SecretStr

from app.core.config import Environment, Settings
from app.main import create_app

CONTRACT_PATH = Path(__file__).parents[1] / "openapi.json"


def render_contract() -> str:
    # Exporting never opens a connection, so the address only has to be valid.
    settings = Settings(
        environment=Environment.TEST,
        database_url=SecretStr("postgresql://unused.invalid/unused"),
        supabase_url=HttpUrl("http://unused.invalid"),
    )
    contract = create_app(settings).openapi()
    return json.dumps(contract, indent=2, sort_keys=True, ensure_ascii=False) + "\n"


def main(arguments: list[str]) -> int:
    contract = render_contract()
    if arguments == ["--check"]:
        if CONTRACT_PATH.exists() and CONTRACT_PATH.read_text(encoding="utf-8") == contract:
            return 0
        print("openapi.json is out of date. Run: uv run python -m app.export_openapi")
        return 1
    CONTRACT_PATH.write_text(contract, encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
