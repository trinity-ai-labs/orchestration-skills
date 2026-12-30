"""Texts to the desk's phone."""

import json
import urllib.request

GATEWAY = "https://texts.example.invalid/v1/messages"


def remind(store, key):
    late = store.one(
        "SELECT COUNT(*) AS n FROM reports WHERE state = 'open' AND due_on < date('now')"
    )["n"]
    if not late:
        return
    request = urllib.request.Request(
        GATEWAY,
        json.dumps({"to": "desk", "text": f"{late} past their date"}).encode(),
        {"Authorization": f"Bearer {key}", "Content-Type": "application/json"},
    )
    urllib.request.urlopen(request, timeout=20).close()
