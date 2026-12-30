"""Appointments outside the centre: X-rays, operations, a second opinion."""

from . import animals, clock, events, store, values
from .answers import Refused, missing
from .routes import route

SHOWN_PAST = 30


@route("GET", "/appointments", "appointments.read")
def every(ask):
    """Those that wait for an outcome, soonest first, and the last ones that have one."""
    chosen = (
        "SELECT appointments.*, animals.name AS animal, animals.species, people.name AS person FROM appointments"
        " JOIN animals ON animals.id = appointments.animal_id JOIN people ON people.id = appointments.person_id WHERE "
    )
    waiting = ask.db.execute(
        chosen + "appointments.outcome IS NULL AND animals.left_at IS NULL ORDER BY appointments.day, appointments.time"
    )
    past = ask.db.execute(
        chosen + "appointments.outcome IS NOT NULL ORDER BY appointments.day DESC, appointments.time DESC LIMIT ?",
        (SHOWN_PAST,),
    )
    return {"waiting": store.rows(waiting), "past": store.rows(past), "today": clock.today()}


@route("POST", "/animals/{id}/appointments", "appointments.write")
def make(ask):
    animal = animals.find_in_care(ask.db, ask.person, ask.id)
    day = values.day(ask.body, "day", "The day")
    if day < clock.today():
        raise Refused("That day has gone by.")
    time = values.times(ask.body, "time", "The time")
    if "," in time:
        raise Refused("An appointment has one time.")
    place = values.text(ask.body, "place", "Where", 120)
    ask.db.execute(
        "INSERT INTO appointments (animal_id, day, time, place, why, person_id) VALUES (?, ?, ?, ?, ?, ?)",
        (animal["id"], day, time, place, values.text(ask.body, "why", "What for", 300), ask.person["id"]),
    )
    events.add(ask.db, ask.person, "booked", animal["id"], note="%s on %s at %s" % (place, day, time))
    return {}


def _waiting(ask):
    appointment = ask.db.execute("SELECT * FROM appointments WHERE id = ?", (ask.id,)).fetchone()
    if not appointment:
        raise missing("appointment")
    animals.find(ask.db, ask.person, appointment["animal_id"])
    if appointment["outcome"] is not None:
        raise Refused("Somebody has written down how that went already.", 409)
    return appointment


@route("POST", "/appointments/{id}/outcome", "appointments.write")
def outcome(ask):
    appointment = _waiting(ask)
    if appointment["day"] > clock.today():
        raise Refused("That is not until %s." % appointment["day"], 409)
    ask.db.execute(
        "UPDATE appointments SET outcome = ? WHERE id = ?",
        (values.text(ask.body, "outcome", "How it went", 1000), appointment["id"]),
    )
    events.add(ask.db, ask.person, "seen", appointment["animal_id"], note=appointment["place"])
    return {}


@route("POST", "/appointments/{id}/cancel", "appointments.write")
def cancel(ask):
    appointment = _waiting(ask)
    ask.db.execute("DELETE FROM appointments WHERE id = ?", (appointment["id"],))
    events.add(
        ask.db, ask.person, "cancelled", appointment["animal_id"],
        note="%s on %s" % (appointment["place"], appointment["day"]),
    )
    return {}
