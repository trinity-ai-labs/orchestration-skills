"""The animals: the list, one animal's record, and what changes it."""

from . import (
    clock,
    events,
    medicines,
    notes,
    placements,
    roles,
    store,
    values,
    wards,
    weights,
)
from .answers import Refused, missing
from .routes import route

PAGE = 10
ENDINGS = ("was released", "died", "went to another centre")
FINDER = ("finder_name", "finder_phone")
LONGEST = {"name": 60, "species": 60, "about": 1000, "found_where": 200, "finder_name": 100, "finder_phone": 30}
LABELS = {
    "name": "The name",
    "species": "The species",
    "about": "The description",
    "found_where": "Where it was found",
    "finder_name": "The finder's name",
    "finder_phone": "The finder's phone",
}

ORDERS = {
    "newest": "animals.admitted DESC, animals.id DESC",
    "name": "animals.name COLLATE NOCASE, animals.id",
    "ward": "wards.position IS NULL, wards.position, animals.name COLLATE NOCASE, animals.id",
}


def find(db, person, animal_id):
    """The animal, for somebody who may see it."""
    visible, given = placements.visible(person)
    animal = db.execute(
        "SELECT * FROM animals WHERE animals.id = ? AND %s" % visible, (animal_id, *given)
    ).fetchone()
    if not animal:
        raise missing("animal")
    return animal


def find_in_care(db, person, animal_id):
    animal = find(db, person, animal_id)
    if animal["left_at"]:
        raise Refused("%s is no longer in care." % animal["name"], 409)
    return animal


def _where(ask):
    """The conditions the list is asked for with, and their values."""
    visible, given = placements.visible(ask.person)
    conditions, given = [visible], list(given)
    conditions.append("animals.left_at IS %s" % ("NOT NULL" if ask.query.get("state") == "left" else "NULL"))
    if ask.query.get("ward", "").isdecimal():
        conditions.append("animals.ward_id = ?")
        given.append(int(ask.query["ward"]))
    if ask.query.get("q", "").strip():
        conditions.append(
            "(animals.name LIKE ? ESCAPE '\\' OR animals.species LIKE ? ESCAPE '\\'"
            " OR animals.found_where LIKE ? ESCAPE '\\')"
        )
        given += [store.like(ask.query["q"].strip())] * 3
    return " AND ".join(conditions), given


@route("GET", "/animals", "animals.read")
def every(ask):
    where, given = _where(ask)
    order = ORDERS.get(ask.query.get("order"), ORDERS["newest"])
    count = ask.db.execute("SELECT COUNT(*) FROM animals WHERE " + where, given).fetchone()[0]
    pages = max(1, -(-count // PAGE))
    page = min(values.page(ask.query), pages)
    found = ask.db.execute(
        "SELECT animals.id, animals.name, animals.species, animals.admitted, animals.left_at, animals.left_how,"
        " wards.name AS ward,"
        " (SELECT people.name FROM placements JOIN people ON people.id = placements.person_id"
        " WHERE placements.animal_id = animals.id AND placements.ended IS NULL) AS fosterer,"
        " (SELECT grams FROM weights WHERE animal_id = animals.id ORDER BY at DESC, id DESC LIMIT 1) AS grams"
        " FROM animals LEFT JOIN wards ON wards.id = animals.ward_id"
        " WHERE %s ORDER BY %s LIMIT ? OFFSET ?" % (where, order),
        (*given, PAGE, (page - 1) * PAGE),
    )
    return {"animals": store.rows(found), "count": count, "page": page, "pages": pages}


@route("GET", "/animals/{id}", "animals.read")
def one(ask):
    animal = dict(find(ask.db, ask.person, ask.id))
    if not roles.may(ask.person, "finders"):
        for field in FINDER:
            del animal[field]
    ward = ask.db.execute("SELECT name FROM wards WHERE id = ?", (animal["ward_id"],)).fetchone()
    animal["ward"] = ward["name"] if ward else None
    animal["placement"] = placements.current(ask.db, animal["id"])
    record = {
        "animal": animal,
        "weights": weights.of(ask.db, animal["id"]),
        "medicines": medicines.of(ask.db, animal["id"]),
    }
    if roles.may(ask.person, "notes.read"):
        record["notes"] = notes.of(ask.db, animal["id"])
    return record


def _field(body, field):
    return values.text(body, field, LABELS[field], LONGEST[field], needed=field in ("name", "species"))


@route("POST", "/animals", "animals.admit")
def admit(ask):
    given = {field: _field(ask.body, field) for field in LABELS}
    grams = values.number(ask.body, "grams", "The weight", 1, 100000)
    ward_id = values.whole(ask.body, "ward", "The ward")
    animal_id = ask.db.execute(
        "INSERT INTO animals (name, species, about, found_where, finder_name, finder_phone, admitted)"
        " VALUES (:name, :species, :about, :found_where, :finder_name, :finder_phone, :admitted)",
        {**given, "admitted": clock.now()},
    ).lastrowid
    ward = wards.put(ask.db, animal_id, ward_id)
    weights.record(ask.db, ask.person, animal_id, grams)
    events.add(ask.db, ask.person, "admitted", animal_id, note=ward)
    return {"id": animal_id}


@route("POST", "/animals/{id}/edit", "animals.edit")
def edit(ask):
    animal = find(ask.db, ask.person, ask.id)
    if values.whole(ask.body, "revision", "The revision") != animal["revision"]:
        raise Refused("Somebody changed this record while you were writing. Look at it again first.", 409)
    fields = [field for field in LABELS if field in ask.body]
    if not roles.may(ask.person, "finders"):
        fields = [field for field in fields if field not in FINDER]
    changes = {}
    for field in fields:
        value = _field(ask.body, field)
        if value != animal[field]:
            changes[field] = (animal[field], value)
            ask.db.execute("UPDATE animals SET %s = ? WHERE id = ?" % field, (value, animal["id"]))
    if changes:
        ask.db.execute("UPDATE animals SET revision = revision + 1 WHERE id = ?", (animal["id"],))
        events.add(ask.db, ask.person, "edited", animal["id"], changes)
    return {}


@route("POST", "/animals/{id}/move", "animals.move")
def move(ask):
    animal = find_in_care(ask.db, ask.person, ask.id)
    if placements.current(ask.db, animal["id"]):
        raise Refused("%s is with a fosterer. Record that it is back first." % animal["name"], 409)
    ward_id = values.whole(ask.body, "ward", "The ward")
    if ward_id != animal["ward_id"]:
        events.add(ask.db, ask.person, "moved", animal["id"], note=wards.put(ask.db, animal["id"], ward_id))
    return {}


@route("POST", "/animals/{id}/leave", "animals.leave")
def leave(ask):
    animal = find_in_care(ask.db, ask.person, ask.id)
    how = values.choice(ask.body, "how", "What happened", ENDINGS)
    ask.db.execute(
        "UPDATE animals SET left_at = ?, left_how = ? WHERE id = ?", (clock.now(), how, animal["id"])
    )
    wards.give_up_bed(ask.db, animal["id"])
    placements.close(ask.db, animal["id"])
    medicines.stop_all(ask.db, animal["id"])
    events.add(ask.db, ask.person, "left", animal["id"], note=how)
    return {}
