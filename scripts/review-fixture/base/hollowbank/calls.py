"""Ringing the person who found an animal, to tell them how it is doing."""

from . import animals, events, values
from .answers import Refused
from .routes import route


@route("GET", "/animals/{id}/calls", "finders")
def every(ask):
    animal = animals.find(ask.db, ask.person, ask.id)
    found = events.find(ask.db, "events.animal_id = ? AND events.kind = 'called'", (animal["id"],), 50)
    return {"calls": [events.tell(event) for event in found]}


@route("POST", "/animals/{id}/calls", "finders")
def add(ask):
    animal = animals.find(ask.db, ask.person, ask.id)
    if not animal["finder_phone"]:
        raise Refused("Nobody left a phone number for %s." % animal["name"], 409)
    said = values.text(ask.body, "said", "What was said", 500)
    finder = "%s on %s" % (animal["finder_name"] or "the finder", animal["finder_phone"])
    events.add(ask.db, ask.person, "called", animal["id"], note="%s: %s" % (finder, said))
    return {}
