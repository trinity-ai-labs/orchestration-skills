"""Weights, in grams."""

from . import animals, clock, events, store, values
from .routes import route


def of(db, animal_id):
    return store.rows(db.execute(
        "SELECT weights.id, weights.grams, weights.at, people.name AS person FROM weights"
        " JOIN people ON people.id = weights.person_id"
        " WHERE animal_id = ? ORDER BY weights.at DESC, weights.id DESC",
        (animal_id,),
    ))


def record(db, person, animal_id, grams):
    db.execute(
        "INSERT INTO weights (animal_id, grams, person_id, at) VALUES (?, ?, ?, ?)",
        (animal_id, grams, person["id"], clock.now()),
    )


@route("POST", "/animals/{id}/weights", "weights.add")
def add(ask):
    animal = animals.find_in_care(ask.db, ask.person, ask.id)
    grams = values.number(ask.body, "grams", "The weight", 1, 100000)
    record(ask.db, ask.person, animal["id"], grams)
    events.add(ask.db, ask.person, "weighed", animal["id"], note="%g" % grams)
    return {}
