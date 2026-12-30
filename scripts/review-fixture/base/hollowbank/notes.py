"""What the staff write down about an animal, for each other."""

from . import animals, clock, store, values
from .routes import route


def of(db, animal_id):
    return store.rows(db.execute(
        "SELECT notes.id, notes.words, notes.at, people.name AS person FROM notes"
        " JOIN people ON people.id = notes.person_id"
        " WHERE animal_id = ? ORDER BY notes.id DESC",
        (animal_id,),
    ))


@route("POST", "/animals/{id}/notes", "notes.add")
def add(ask):
    animal = animals.find(ask.db, ask.person, ask.id)
    ask.db.execute(
        "INSERT INTO notes (animal_id, words, person_id, at) VALUES (?, ?, ?, ?)",
        (animal["id"], values.text(ask.body, "words", "The note", 2000), ask.person["id"], clock.now()),
    )
    return {}
