"""Who is asking."""

import dataclasses
import hashlib
import hmac
import secrets

from .values import Refused, SignedOut

ROUNDS = 100_000


@dataclasses.dataclass(frozen=True)
class Person:
    id: int
    name: str
    role: str
    calendar_key: str

    @property
    def desk(self):
        return self.role in ("caretaker", "manager")


def _person(row):
    return Person(row["id"], row["name"], row["role"], row["calendar_key"])


def hashed(password, salt):
    return hashlib.pbkdf2_hmac("sha256", password.encode(), salt, ROUNDS)


def sign_in(store, name, password):
    """Start a session and return its token."""
    row = store.one("SELECT * FROM people WHERE name = ?", name)
    if row is None or not hmac.compare_digest(hashed(password, row["salt"]), row["password"]):
        raise Refused("that name and password do not go together")
    token = secrets.token_urlsafe(24)
    if not store.changed(
        "INSERT INTO sessions SELECT ?, id FROM people WHERE id = ? AND active", token, row["id"]
    ):
        raise Refused("you have been switched off: ask the office")
    return token


def sign_out(store, token):
    store.changed("DELETE FROM sessions WHERE token = ?", token)


def signed_in(store, token):
    row = store.one(
        "SELECT people.* FROM sessions JOIN people ON people.id = sessions.person_id"
        " WHERE sessions.token = ?",
        token,
    )
    if row is None:
        raise SignedOut("sign in first")
    return _person(row)


def by_calendar_key(store, key):
    row = store.one("SELECT * FROM people WHERE calendar_key = ?", key)
    return row and _person(row)


def desk_only(person):
    if not person.desk:
        raise Refused("only the desk does this")


def manager_only(person):
    if person.role != "manager":
        raise Refused("only a manager does this")
