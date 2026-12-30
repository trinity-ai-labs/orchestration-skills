"""What is in the store room."""

from . import clock, events, store, values
from .answers import Refused, missing
from .routes import route


def listed(db):
    return store.rows(db.execute(
        "SELECT id, name, kind, unit, amount, low, counted, amount <= low AS short FROM supplies"
        " ORDER BY kind, name COLLATE NOCASE"
    ))


@route("GET", "/supplies", "supplies.read")
def every(ask):
    return {"supplies": listed(ask.db)}


@route("POST", "/supplies/count", "supplies.count")
def count(ask):
    """Set what was counted. Only the lines somebody wrote a number in are sent."""
    counts = ask.body.get("counts")
    if not isinstance(counts, dict) or not counts or len(counts) > 200:
        raise Refused("Write down at least one count.")
    for number in counts:
        found = ask.db.execute(
            "SELECT * FROM supplies WHERE id = ?", (int(number) if number.isdecimal() else 0,)
        ).fetchone()
        if not found:
            raise missing("supply")
        amount = values.number(counts, number, found["name"])
        ask.db.execute(
            "UPDATE supplies SET amount = ?, counted = ? WHERE id = ?", (amount, clock.now(), found["id"])
        )
        events.add(ask.db, ask.person, "counted", note="%s: %g %s" % (found["name"], amount, found["unit"]))
    return {}
