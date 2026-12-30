"""Carry out a request once, however often it arrives.

The page gives each write a key and sends the same key when it tries again. The
first answer is kept for a while and given again to the same person.
"""

import json

from . import clock
from .answers import Answer

KEPT = 2 * 60


def recall(db, person, key):
    db.execute("DELETE FROM done WHERE at < ?", (clock.now() - KEPT,))
    row = db.execute(
        "SELECT status, body FROM done WHERE person_id = ? AND key = ?", (person["id"], key)
    ).fetchone()
    return Answer(json.loads(row["body"]), row["status"]) if row else None


def keep(db, person, key, answer):
    db.execute(
        "INSERT INTO done (person_id, key, status, body, at) VALUES (?, ?, ?, ?, ?)",
        (person["id"], key, answer.status, json.dumps(answer.body), clock.now()),
    )
