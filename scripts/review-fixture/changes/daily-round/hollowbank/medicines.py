"""The medicines an animal is given, and at which times of day."""

from . import animals, clock, doses, events, store, values
from .answers import Refused, missing
from .routes import route

UNITS = ("ml", "mg", "tablets", "drops")

CURRENT = "medicines.stopped IS NULL AND (medicines.until IS NULL OR medicines.until >= :today)"


def of(db, animal_id):
    """Those it is on today."""
    found = db.execute(
        "SELECT id, name, amount, unit, times, batch, until, started FROM medicines"
        " WHERE animal_id = :animal AND %s ORDER BY name COLLATE NOCASE, id" % CURRENT,
        {"animal": animal_id, "today": clock.today()},
    )
    medicines = store.rows(found)
    for medicine in medicines:
        medicine["next"] = doses.next_due(db, medicine)
        medicine["times"] = medicine["times"].split(",")
    return medicines


def _named(medicine):
    return "%s, %g %s at %s" % (
        medicine["name"], medicine["amount"], medicine["unit"], medicine["times"].replace(",", " and ")
    )


@route("POST", "/animals/{id}/medicines", "medicines.write")
def prescribe(ask):
    animal = animals.find_in_care(ask.db, ask.person, ask.id)
    medicine = {
        "animal_id": animal["id"],
        "name": values.text(ask.body, "name", "The medicine", 100),
        "amount": values.number(ask.body, "amount", "The amount", 0.01, 10000),
        "unit": values.choice(ask.body, "unit", "The unit", UNITS),
        "times": values.times(ask.body, "times", "When"),
        "batch": values.text(ask.body, "batch", "The batch", 40, needed=False),
        "until": values.day(ask.body, "until", "The last day", needed=False),
        "person_id": ask.person["id"],
        "started": clock.now(),
    }
    if medicine["until"] and medicine["until"] < clock.today():
        raise Refused("The last day has gone by already.")
    ask.db.execute(
        "INSERT INTO medicines (animal_id, name, amount, unit, times, batch, until, person_id, started)"
        " VALUES (:animal_id, :name, :amount, :unit, :times, :batch, :until, :person_id, :started)",
        medicine,
    )
    events.add(ask.db, ask.person, "prescribed", animal["id"], note=_named(medicine))
    return {}


@route("POST", "/medicines/{id}/stop", "medicines.write")
def stop(ask):
    medicine = ask.db.execute("SELECT * FROM medicines WHERE id = ?", (ask.id,)).fetchone()
    if not medicine:
        raise missing("medicine")
    animals.find(ask.db, ask.person, medicine["animal_id"])
    if not medicine["stopped"]:
        ask.db.execute("UPDATE medicines SET stopped = ? WHERE id = ?", (clock.now(), medicine["id"]))
        events.add(ask.db, ask.person, "stopped", medicine["animal_id"], note=medicine["name"])
    return {}


def stop_all(db, animal_id):
    db.execute(
        "UPDATE medicines SET stopped = ? WHERE animal_id = ? AND stopped IS NULL", (clock.now(), animal_id)
    )
