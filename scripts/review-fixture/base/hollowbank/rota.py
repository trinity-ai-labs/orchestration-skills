"""Who is in when: three shifts a day, and the people down for each."""

from . import clock, events, roles, store, values
from .answers import Refused, missing
from .routes import route

PARTS = ("morning", "afternoon", "night")
WANTED = {"morning": 2, "afternoon": 2, "night": 1}
WEEK = 7
AHEAD = 90


def _monday(day):
    """The Monday of a day's week."""
    return clock.days_from(day, -clock.weekday(day))


@route("GET", "/rota", "rota.read")
def week(ask):
    """The week a day falls in, this one where none is asked for."""
    start = _monday(values.day(ask.query, "day", "The day", needed=False) or clock.today())
    days = [clock.days_from(start, count) for count in range(WEEK)]
    found = store.rows(ask.db.execute(
        "SELECT shifts.id, shifts.day, shifts.part, shifts.person_id, people.name AS person FROM shifts"
        " JOIN people ON people.id = shifts.person_id WHERE shifts.day BETWEEN ? AND ? AND people.active"
        " ORDER BY people.name COLLATE NOCASE",
        (days[0], days[-1]),
    ))
    return {
        "before": clock.days_from(start, -WEEK),
        "after": clock.days_from(start, WEEK),
        "today": clock.today(),
        "days": [
            {
                "day": day,
                "shifts": [
                    {
                        "part": part, "wanted": WANTED[part],
                        "people": [each for each in found if each["day"] == day and each["part"] == part],
                    }
                    for part in PARTS
                ],
            }
            for day in days
        ],
    }


@route("GET", "/rota/people", "rota.others")
def who_can(ask):
    """The staff a coordinator can put down."""
    marks = ", ".join("?" for _ in roles.STAFF)
    return {"people": store.rows(ask.db.execute(
        "SELECT id, name FROM people WHERE active AND role IN (%s) ORDER BY name COLLATE NOCASE" % marks, roles.STAFF
    ))}


def _coming(day):
    if day < clock.today():
        raise Refused("That day has gone by.")
    if day > clock.days_from(clock.today(), AHEAD):
        raise Refused("The rota goes %d days ahead." % AHEAD)
    return day


@route("POST", "/rota", "rota.write")
def put_down(ask):
    """Put yourself down for a shift, or somebody else where you may."""
    day = _coming(values.day(ask.body, "day", "The day"))
    part = values.choice(ask.body, "part", "The shift", PARTS)
    person = ask.person
    if ask.body.get("person") is not None:
        person_id = values.whole(ask.body, "person", "The person")
        if person_id != ask.person["id"] and not roles.may(ask.person, "rota.others"):
            raise Refused("Only a coordinator puts somebody else down.", 403)
        person = ask.db.execute("SELECT * FROM people WHERE id = ? AND active", (person_id,)).fetchone()
        if not person or person["role"] not in roles.STAFF:
            raise missing("person on the staff")
    added = ask.db.execute(
        "INSERT INTO shifts (day, part, person_id) VALUES (?, ?, ?) ON CONFLICT DO NOTHING", (day, part, person["id"])
    )
    if added.rowcount and person["id"] != ask.person["id"]:
        events.add(ask.db, ask.person, "put-down", note="%s for the %s of %s" % (person["name"], part, day))
    return {}


@route("POST", "/rota/{id}/off", "rota.write")
def take_off(ask):
    shift = ask.db.execute(
        "SELECT shifts.*, people.name FROM shifts JOIN people ON people.id = shifts.person_id WHERE shifts.id = ?",
        (ask.id,),
    ).fetchone()
    if not shift:
        raise missing("shift")
    if shift["person_id"] != ask.person["id"] and not roles.may(ask.person, "rota.others"):
        raise Refused("Only %s or a coordinator can do that." % shift["name"], 403)
    _coming(shift["day"])
    ask.db.execute("DELETE FROM shifts WHERE id = ?", (shift["id"],))
    if shift["person_id"] != ask.person["id"]:
        events.add(
            ask.db, ask.person, "taken-off", note="%s for the %s of %s" % (shift["name"], shift["part"], shift["day"])
        )
    return {}
