"""Settings: settings.json, then .env, then the environment, the last one winning."""

import json
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PREFIX = "HOLLOWBANK_"


def _env_file():
    path = ROOT / ".env"
    if not path.exists():
        return {}
    found = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line and not line.startswith("#") and "=" in line:
            name, value = line.split("=", 1)
            found[name.strip()] = value.strip()
    return found


def read():
    settings = json.loads((ROOT / "settings.json").read_text(encoding="utf-8"))
    for source in (_env_file(), os.environ):
        for name in settings:
            value = source.get(PREFIX + name.upper())
            if value is not None:
                settings[name] = value
    settings["port"] = int(settings["port"])
    return settings
