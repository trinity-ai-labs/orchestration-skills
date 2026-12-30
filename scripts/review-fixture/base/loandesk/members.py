"""Who is asking."""

import dataclasses


class Refused(Exception):
    """The member may not do this."""


class Missing(Exception):
    """There is no such thing."""


@dataclasses.dataclass(frozen=True)
class Member:
    id: int
    name: str
    level: int
    staff: bool


def signed_in(store, token):
    row = store.one("SELECT * FROM members WHERE token = ?", token)
    if row is None:
        raise Refused("sign in first")
    return Member(row["id"], row["name"], int(row["level"]), bool(row["staff"]))


def staff_only(member):
    if not member.staff:
        raise Refused("staff only")
