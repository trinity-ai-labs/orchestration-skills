"""The kinds of report, from kinds.json."""

import json

from .config import ROOT
from .people import manager_only
from .values import number


def refresh(store):
    with store.transaction():
        for kind in json.loads((ROOT / "kinds.json").read_text()):
            store.insert(
                "INSERT INTO kinds (name, label, days) VALUES (?, ?, ?) ON CONFLICT (name)"
                " DO UPDATE SET label = excluded.label, days = excluded.days",
                kind["name"], kind["label"], kind["days"],
            )


def listing(store):
    return store.rows("SELECT * FROM kinds ORDER BY label")


def set_days(store, person, days):
    """Change how many days kinds are given, from a value for each name."""
    manager_only(person)
    chosen = [(number(days, name, 1, 90), name) for name in days]
    with store.transaction():
        for value, name in chosen:
            store.changed("UPDATE kinds SET days = ? WHERE name = ?", value, name)
    return listing(store)
