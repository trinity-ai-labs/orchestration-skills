"""Settings: the environment, then .env, then settings.json."""

import json
import os
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent


def _env_file():
    path = ROOT / ".env"
    if not path.is_file():
        return {}
    pairs = (line.split("=", 1) for line in path.read_text().splitlines() if "=" in line)
    return {name.strip(): value.strip() for name, value in pairs}


def load():
    defaults = json.loads((ROOT / "settings.json").read_text())
    values = {**_env_file(), **os.environ}
    return {
        "database_url": values.get("LOANDESK_DATABASE_URL", defaults["database_url"]),
        "port": int(values.get("LOANDESK_PORT", defaults["port"])),
        "payment_key": values.get("LOANDESK_PAYMENT_KEY", ""),
    }
