"""What was done, by whom, kept for good and told in plain words."""

import json

from . import clock, store
from .routes import route

PAGE = 30

NAMES = {
    "name": "the name",
    "species": "the species",
    "about": "the description",
    "found_where": "where it was found",
    "finder_name": "the finder's name",
    "finder_phone": "the finder's phone",
}


def add(db, person, kind, animal_id=None, changes=None, note=""):
    db.execute(
        "INSERT INTO events (kind, animal_id, person_id, changes, note, at) VALUES (?, ?, ?, ?, ?, ?)",
        (kind, animal_id, person["id"], json.dumps(changes or {}), note, clock.now()),
    )


def find(db, where, values, most):
    found = db.execute(
        "SELECT events.*, people.name AS person, animals.name AS animal FROM events"
        " JOIN people ON people.id = events.person_id"
        " LEFT JOIN animals ON animals.id = events.animal_id"
        " WHERE %s ORDER BY events.id DESC LIMIT ?" % where,
        (*values, most),
    )
    events = store.rows(found)
    for event in events:
        event["changes"] = json.loads(event["changes"])
    return events


def _edited(event):
    parts = [
        "%s from “%s” to “%s”" % (NAMES[field], before or "nothing", after or "nothing")
        for field, (before, after) in event["changes"].items()
    ]
    return "changed " + ", ".join(parts) if parts else "changed the record"


SENTENCES = {
    "admitted": lambda event: "admitted it to %s" % event["note"],
    "edited": _edited,
    "moved": lambda event: "moved it to %s" % event["note"],
    "left": lambda event: "recorded that it %s" % event["note"],
    "weighed": lambda event: "weighed it: %s g" % event["note"],
    "prescribed": lambda event: "prescribed %s" % event["note"],
    "stopped": lambda event: "stopped %s" % event["note"],
    "gave": lambda event: "gave it %s" % event["note"],
    "took-back": lambda event: "took back having given it %s" % event["note"],
    "fed": lambda event: "fed it %s" % event["note"],
    "unfed": lambda event: "took back a feed",
    "called": lambda event: "rang %s" % event["note"],
    "counted": lambda event: "counted %s" % event["note"],
    "booked": lambda event: "made an appointment at %s" % event["note"],
    "seen": lambda event: "wrote down how it went at %s" % event["note"],
    "cancelled": lambda event: "cancelled the appointment at %s" % event["note"],
    "put-down": lambda event: "put down %s" % event["note"],
    "taken-off": lambda event: "took off %s" % event["note"],
    "given": lambda event: "took in a gift of %s" % event["note"],
    "joined": lambda event: "added %s" % event["note"],
    "switched-off": lambda event: "switched off %s" % event["note"],
    "switched-on": lambda event: "switched %s back on" % event["note"],
}


def tell(event):
    """An event as the page shows it."""
    return {
        "id": event["id"],
        "at": event["at"],
        "person": event["person"],
        "animal_id": event["animal_id"],
        "animal": event["animal"],
        "words": SENTENCES[event["kind"]](event),
    }


@route("GET", "/activity", "activity")
def activity(ask):
    """The newest events, those before one, or those after one."""
    before, after = ask.query.get("before", ""), ask.query.get("after", "")
    if after.isdecimal():
        events = find(ask.db, "events.id > ?", (int(after),), PAGE * 10)
    elif before.isdecimal():
        events = find(ask.db, "events.id < ?", (int(before),), PAGE + 1)
    else:
        events = find(ask.db, "1", (), PAGE + 1)
    more = not after and len(events) > PAGE
    return {"events": [tell(event) for event in (events[:PAGE] if more else events)], "more": more}
