"""The kinds of report, from kinds.json."""

import json

from .config import ROOT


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
