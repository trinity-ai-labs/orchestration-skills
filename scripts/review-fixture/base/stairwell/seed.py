"""Sample people and reports."""

import secrets
import sys

from .people import hashed

PEOPLE = [
    (1, "Ada", "flat 3", "resident"),
    (2, "Ben", "flat 7", "resident"),
    (3, "Cam", "the desk", "caretaker"),
    (4, "Dee", "the desk", "caretaker"),
    (5, "Eve", "the office", "manager"),
]
# who, kind, title, detail, private, days until due
REPORTS = [
    (1, "water", "Kitchen tap drips", "Cold tap, about once a second.", 0, -1),
    (2, "light", "Landing light is out", "Second floor, by the lift.", 0, 2),
    (2, "doors", "Front door key lost", "I need a new key for flat 7.", 1, 5),
    (1, "other", "Bins are full", "The blue ones, since Monday.", 0, 12),
]


def fill(store):
    if store.one("SELECT id FROM people LIMIT 1"):
        sys.exit("the database already has people in it")
    with store.transaction():
        for person_id, name, flat, role in PEOPLE:
            salt = secrets.token_bytes(16)
            store.insert(
                "INSERT INTO people (id, name, flat, role, salt, password, calendar_key)"
                " VALUES (?, ?, ?, ?, ?, ?, ?)",
                person_id, name, flat, role, salt, hashed(f"{name.lower()}-door", salt),
                secrets.token_urlsafe(24),
            )
        for person_id, kind, title, detail, private, days in REPORTS:
            report_id = store.insert(
                "INSERT INTO reports (person_id, kind, title, detail, private, due_on)"
                " VALUES (?, ?, ?, ?, ?, date('now', ?))",
                person_id, kind, title, detail, private, f"{days} days",
            )
            store.insert(
                "INSERT INTO events (report_id, person_id, said) VALUES (?, ?, 'filed it')",
                report_id, person_id,
            )
