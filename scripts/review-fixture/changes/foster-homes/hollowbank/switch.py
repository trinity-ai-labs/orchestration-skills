"""The centre's tablets, passed from hand to hand: each of the staff goes on under their own name."""

from . import people, store, tries, values
from .answers import Answer, Refused, refusal
from .routes import route


@route("POST", "/tablets", "tablets")
def become_tablet(ask):
    """Turn the browser this came from into a tablet of the centre's."""
    session, cookie = people.start_session(ask.db, ask.person["id"], "tablet", tablet=ask.session["id"])
    ask.db.execute("DELETE FROM sessions WHERE id = ?", (ask.session["id"],))
    return Answer({"me": people.me(session, ask.person)}, cookie=cookie)


@route("POST", "/pin", "pin")
def set_pin(ask):
    pin = values.text(ask.body, "pin", "The PIN", 4)
    if len(pin) != 4 or not (pin.isascii() and pin.isdecimal()):
        raise Refused("A PIN is four digits.")
    ask.db.execute("UPDATE people SET pin = ? WHERE id = ?", (people.scramble(pin), ask.person["id"]))
    return {}


@route("GET", "/switch", "switch")
def who_can(ask):
    found = ask.db.execute(
        "SELECT id, name FROM people WHERE active AND pin IS NOT NULL AND id != ? ORDER BY name COLLATE NOCASE",
        (ask.person["id"],),
    )
    return {"people": store.rows(found)}


@route("POST", "/switch", "switch")
def switch(ask):
    """Go on as somebody else, who shows with their PIN that they are holding the tablet."""
    tablet = "tablet:%d" % ask.session["tablet"]
    if tries.too_many(ask.db, tablet):
        return refusal("Too many wrong PINs on this tablet. Wait a quarter of an hour.", 429)
    person = ask.db.execute(
        "SELECT * FROM people WHERE id = ? AND active AND pin IS NOT NULL",
        (values.whole(ask.body, "person", "Who you are"),),
    ).fetchone()
    if not person or not people.matches(values.text(ask.body, "pin", "The PIN", 4), person["pin"]):
        tries.failed(ask.db, tablet)
        return refusal("That is not the right PIN.", 403)
    session, cookie = people.start_session(ask.db, person["id"], "tablet", tablet=ask.session["tablet"])
    ask.db.execute("DELETE FROM sessions WHERE id = ?", (ask.session["id"],))
    return Answer({"me": people.me(session, person)}, cookie=cookie)
