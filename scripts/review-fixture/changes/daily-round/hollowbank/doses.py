"""The daily round: which doses are due, and who gave them."""

from . import animals, clock, events, values
from .answers import Refused, missing
from .routes import route

EARLY = 60 * 60
LONGEST_WAIT = 7 * clock.DAY


def made_at(body):
    """When something was recorded, which may be a while before it could be sent."""
    now = clock.now()
    at = min(values.whole(body, "at", "The moment"), now)
    if at < now - LONGEST_WAIT:
        raise Refused("That was recorded more than a week ago.")
    return at


def _given(db, first_day):
    """Doses recorded since a day, by medicine, day and time."""
    found = db.execute(
        "SELECT doses.medicine_id, doses.day, doses.time, doses.at, doses.person_id, people.name AS person"
        " FROM doses JOIN people ON people.id = doses.person_id WHERE doses.day >= ?",
        (first_day,),
    )
    return {(row["medicine_id"], row["day"], row["time"]): dict(row) for row in found}


def _times(medicine, day):
    """The times of day a medicine is due on a day."""
    if medicine["until"] and day > medicine["until"]:
        return []
    return [time for time in medicine["times"].split(",") if clock.moment(day, time) >= medicine["started"]]


def _on_round(db, day, given):
    medicines = db.execute(
        "SELECT medicines.*, animals.name AS animal, animals.species, wards.name AS ward FROM medicines"
        " JOIN animals ON animals.id = medicines.animal_id JOIN wards ON wards.id = animals.ward_id"
        " WHERE medicines.stopped IS NULL"
        " ORDER BY wards.position, animals.name COLLATE NOCASE, medicines.name COLLATE NOCASE"
    )
    return [
        {
            "medicine_id": medicine["id"], "medicine": medicine["name"],
            "amount": medicine["amount"], "unit": medicine["unit"],
            "animal_id": medicine["animal_id"], "animal": medicine["animal"], "species": medicine["species"],
            "ward": medicine["ward"], "day": day, "time": time, "due": clock.moment(day, time),
            "given": given.get((medicine["id"], day, time)),
        }
        for medicine in medicines for time in _times(medicine, day)
    ]


@route("GET", "/round", "round.read")
def today(ask):
    """Today's doses, and those nobody recorded yesterday."""
    day = clock.today()
    yesterday = clock.days_from(day, -1)
    given = _given(ask.db, yesterday)
    return {
        "missed": [dose for dose in _on_round(ask.db, yesterday, given) if not dose["given"]],
        "doses": _on_round(ask.db, day, given),
    }


def next_due(db, medicine):
    """The next moment a medicine is to be given, going by what is recorded."""
    day = clock.today()
    given = _given(db, day)
    for each in (day, clock.days_from(day, 1)):
        for time in _times(medicine, each):
            if (medicine["id"], each, time) not in given:
                return clock.moment(each, time)
    return None


def open_today(db, animal_id):
    """An animal's doses on today's round that nobody has recorded."""
    day = clock.today()
    given = _given(db, day)
    medicines = db.execute("SELECT * FROM medicines WHERE animal_id = ? AND stopped IS NULL", (animal_id,))
    return [
        "%s at %s" % (medicine["name"], time)
        for medicine in medicines for time in _times(medicine, day)
        if (medicine["id"], day, time) not in given
    ]


def _dose(ask):
    """The medicine, day and time a request is about."""
    medicine = ask.db.execute(
        "SELECT * FROM medicines WHERE id = ?", (values.whole(ask.body, "medicine", "The medicine"),)
    ).fetchone()
    if not medicine:
        raise missing("medicine")
    animals.find(ask.db, ask.person, medicine["animal_id"])
    day = values.day(ask.body, "day", "The day")
    return medicine, day, values.choice(ask.body, "time", "The time", _times(medicine, day))


@route("POST", "/doses", "doses.give")
def give(ask):
    medicine, day, time = _dose(ask)
    at, due = made_at(ask.body), clock.moment(day, time)
    if medicine["stopped"] and medicine["stopped"] < due:
        raise Refused("%s was stopped before then." % medicine["name"], 409)
    if at < due - EARLY:
        raise Refused("It is too early for the %s dose. It can be recorded from an hour before." % time, 409)
    if due < clock.now() - LONGEST_WAIT:
        raise Refused("That dose was due more than a week ago.")
    before = _given(ask.db, day).get((medicine["id"], day, time))
    if before:
        if before["person_id"] == ask.person["id"]:
            return {}
        raise Refused("%s has recorded the %s dose already." % (before["person"], time), 409)
    ask.db.execute(
        "INSERT INTO doses (medicine_id, day, time, person_id, at) VALUES (?, ?, ?, ?, ?)",
        (medicine["id"], day, time, ask.person["id"], at),
    )
    events.add(ask.db, ask.person, "gave", medicine["animal_id"], note=_named(medicine, time))
    return {}


@route("POST", "/doses/back", "doses.give")
def take_back(ask):
    medicine, day, time = _dose(ask)
    gone = ask.db.execute(
        "DELETE FROM doses WHERE medicine_id = ? AND day = ? AND time = ? AND person_id = ? AND at >= ?",
        (medicine["id"], day, time, ask.person["id"], clock.moment(clock.today())),
    )
    if not gone.rowcount:
        raise Refused("Only whoever recorded a dose can take it back, on the same day.", 409)
    events.add(ask.db, ask.person, "took-back", medicine["animal_id"], note=_named(medicine, time))
    return {}


def _named(medicine, time):
    return "%s, %g %s, for %s" % (medicine["name"], medicine["amount"], medicine["unit"], time)
