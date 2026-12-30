"""Animals in foster homes: who has which, and who stands in for whom."""

from . import animals, clock, events, store, values, wards, weights
from .answers import Refused, missing
from .routes import route

LONGEST_COVER = 60


def held_by(person):
    """The placements that are a fosterer's: their own, and those of whoever they cover for today."""
    return (
        "(placements.person_id = ? OR placements.person_id IN"
        " (SELECT covers.person_id FROM covers WHERE covers.cover_id = ? AND ? BETWEEN covers.first AND covers.last))",
        (person["id"], person["id"], clock.today()),
    )


def visible(person):
    """The condition for the animals somebody may see, and its values."""
    if person["role"] != "fosterer":
        return "1", ()
    held, given = held_by(person)
    return (
        "animals.id IN (SELECT placements.animal_id FROM placements WHERE placements.ended IS NULL AND %s)" % held,
        given,
    )


def current(db, animal_id):
    """Where an animal is placed now, or None."""
    row = db.execute(
        "SELECT placements.id, placements.person_id, placements.from_ward, placements.until, people.name AS person"
        " FROM placements JOIN people ON people.id = placements.person_id"
        " WHERE placements.animal_id = ? AND placements.ended IS NULL",
        (animal_id,),
    ).fetchone()
    return dict(row) if row else None


def close(db, animal_id):
    db.execute(
        "UPDATE placements SET ended = ? WHERE animal_id = ? AND ended IS NULL", (clock.now(), animal_id)
    )


def _fosterers(db):
    """Those with the most room come first."""
    return store.rows(db.execute(
        "SELECT people.id, people.name, people.phone, people.room, COUNT(placements.id) AS out FROM people"
        " LEFT JOIN placements ON placements.person_id = people.id AND placements.ended IS NULL"
        " WHERE people.role = 'fosterer' AND people.active GROUP BY people.id"
        " ORDER BY people.room - COUNT(placements.id) DESC, people.name COLLATE NOCASE"
    ))


@route("GET", "/fosterers", "fosterers.read")
def every(ask):
    out = ask.db.execute(
        "SELECT placements.id, placements.animal_id, placements.until, placements.note, placements.placed,"
        " animals.name AS animal, people.name AS person FROM placements"
        " JOIN animals ON animals.id = placements.animal_id JOIN people ON people.id = placements.person_id"
        " WHERE placements.ended IS NULL ORDER BY placements.until, animals.name COLLATE NOCASE"
    )
    return {"fosterers": _fosterers(ask.db), "placements": store.rows(out)}


@route("POST", "/animals/{id}/place", "place")
def place(ask):
    animal = animals.find_in_care(ask.db, ask.person, ask.id)
    if current(ask.db, animal["id"]):
        raise Refused("%s is with a fosterer already." % animal["name"], 409)
    person_id = values.whole(ask.body, "person", "The fosterer")
    fosterer = next((each for each in _fosterers(ask.db) if each["id"] == person_id), None)
    if not fosterer:
        raise missing("fosterer")
    if fosterer["out"] >= fosterer["room"]:
        raise Refused("%s has no room just now." % fosterer["name"], 409)
    until = values.day(ask.body, "until", "The day it comes back")
    if until < clock.today():
        raise Refused("The day it comes back has gone by already.")
    ask.db.execute(
        "INSERT INTO placements (animal_id, person_id, from_ward, until, note, placed) VALUES (?, ?, ?, ?, ?, ?)",
        (
            animal["id"], fosterer["id"], animal["ward_id"], until,
            values.text(ask.body, "note", "The note", 500, needed=False), clock.now(),
        ),
    )
    wards.give_up_bed(ask.db, animal["id"])
    events.add(ask.db, ask.person, "placed", animal["id"], note=fosterer["name"])
    return {}


@route("POST", "/animals/{id}/back", "place")
def back(ask):
    """Weigh an animal in again, and put it in the ward it came from."""
    animal = animals.find_in_care(ask.db, ask.person, ask.id)
    placement = current(ask.db, animal["id"])
    if not placement:
        raise Refused("%s is not with a fosterer." % animal["name"], 409)
    grams = values.number(ask.body, "grams", "The weight", 1, 100000)
    close(ask.db, animal["id"])
    ask.db.execute("UPDATE animals SET ward_id = ? WHERE id = ?", (placement["from_ward"], animal["id"]))
    weights.record(ask.db, ask.person, animal["id"], grams)
    events.add(ask.db, ask.person, "back", animal["id"], note="%s, at %g g" % (placement["person"], grams))
    return {}


@route("POST", "/room", "fostering")
def room(ask):
    count = values.whole(ask.body, "room", "The number of animals", 0, 20)
    ask.db.execute("UPDATE people SET room = ? WHERE id = ?", (count, ask.person["id"]))
    return {}


def _covers(db, where, given):
    return store.rows(db.execute(
        "SELECT covers.id, covers.first, covers.last, away.name AS person, instead.name AS cover FROM covers"
        " JOIN people AS away ON away.id = covers.person_id JOIN people AS instead ON instead.id = covers.cover_id"
        " WHERE covers.last >= ? AND %s = ? ORDER BY covers.first" % where,
        (clock.today(), given),
    ))


@route("GET", "/covers", "fostering")
def covers(ask):
    others = [
        {"id": each["id"], "name": each["name"]}
        for each in _fosterers(ask.db) if each["id"] != ask.person["id"]
    ]
    return {
        "room": ask.person["room"],
        "for_me": _covers(ask.db, "covers.person_id", ask.person["id"]),
        "by_me": _covers(ask.db, "covers.cover_id", ask.person["id"]),
        "others": others,
    }


@route("POST", "/covers", "fostering")
def cover(ask):
    cover_id = values.whole(ask.body, "cover", "Who covers")
    first = values.day(ask.body, "first", "The first day")
    last = values.day(ask.body, "last", "The last day")
    if cover_id == ask.person["id"] or cover_id not in [each["id"] for each in _fosterers(ask.db)]:
        raise missing("fosterer")
    if not clock.today() <= last or not first <= last:
        raise Refused("The last day has to come after the first, and not have gone by.")
    if last > clock.days_from(first, LONGEST_COVER):
        raise Refused("Nobody covers for longer than %d days at a time." % LONGEST_COVER)
    ask.db.execute(
        "INSERT INTO covers (person_id, cover_id, first, last) VALUES (?, ?, ?, ?)",
        (ask.person["id"], cover_id, first, last),
    )
    return {}


@route("POST", "/covers/{id}/end", "fostering")
def end_cover(ask):
    ask.db.execute("DELETE FROM covers WHERE id = ? AND person_id = ?", (ask.id, ask.person["id"]))
    return {}
