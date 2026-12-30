"""Everything that was done for one animal, for the whole staff to read."""

from . import animals, events, roles
from .routes import route


def _without_finder(event):
    changes = {field: change for field, change in event["changes"].items() if field not in animals.FINDER}
    return {**event, "changes": changes}


@route("GET", "/animals/{id}/history", "history")
def of(ask):
    animal = animals.find(ask.db, ask.person, ask.id)
    where, given = "events.animal_id = ?", [animal["id"]]
    if ask.query.get("before", "").isdecimal():
        where += " AND events.id < ?"
        given.append(int(ask.query["before"]))
    knows_finder = roles.may(ask.person, "finders")
    if not knows_finder:
        where += " AND events.kind != 'called'"
    found = events.find(ask.db, where, given, events.PAGE + 1)
    if not knows_finder:
        found = [_without_finder(event) for event in found]
    return {
        "animal": animal["name"],
        "events": [events.tell(event) for event in found[:events.PAGE]],
        "more": len(found) > events.PAGE,
    }
