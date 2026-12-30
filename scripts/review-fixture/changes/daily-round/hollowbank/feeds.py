"""What each animal is fed, out of the store room."""

from . import animals, clock, doses, events, store, values
from .answers import missing
from .routes import route


@route("GET", "/animals/{id}/feeds", "feeds.read")
def every(ask):
    """Those of the last two days, newest first."""
    animal = animals.find(ask.db, ask.person, ask.id)
    found = ask.db.execute(
        "SELECT feeds.id, feeds.amount, feeds.at, supplies.name AS food, supplies.unit, people.name AS person,"
        " feeds.person_id = ? AND feeds.at >= ? AS removable FROM feeds"
        " JOIN supplies ON supplies.id = feeds.supply_id JOIN people ON people.id = feeds.person_id"
        " WHERE feeds.animal_id = ? AND feeds.at >= ? ORDER BY feeds.at DESC, feeds.id DESC",
        (ask.person["id"], clock.moment(clock.today()), animal["id"], clock.moment(clock.days_from(clock.today(), -1))),
    )
    return {"feeds": store.rows(found)}


@route("POST", "/animals/{id}/feeds", "feeds.add")
def add(ask):
    animal = animals.find(ask.db, ask.person, ask.id)
    food = ask.db.execute(
        "SELECT * FROM supplies WHERE id = ? AND kind = 'Food'", (values.whole(ask.body, "food", "The food"),)
    ).fetchone()
    if not food:
        raise missing("food")
    amount = values.number(ask.body, "amount", "The amount", 0.01, 10000)
    ask.db.execute(
        "INSERT INTO feeds (animal_id, supply_id, amount, person_id, at) VALUES (?, ?, ?, ?, ?)",
        (animal["id"], food["id"], amount, ask.person["id"], doses.made_at(ask.body)),
    )
    ask.db.execute("UPDATE supplies SET amount = amount - ? WHERE id = ?", (amount, food["id"]))
    events.add(ask.db, ask.person, "fed", animal["id"], note="%g %s of %s" % (amount, food["unit"], food["name"]))
    return {}


@route("POST", "/feeds/{id}/remove", "feeds.add")
def remove(ask):
    """Take back a feed somebody logged by mistake, and put the food back in stock."""
    feed = ask.db.execute(
        "SELECT * FROM feeds WHERE id = ? AND person_id = ? AND at >= ?",
        (ask.id, ask.person["id"], clock.moment(clock.today())),
    ).fetchone()
    if not feed:
        raise missing("feed of yours today")
    ask.db.execute("DELETE FROM feeds WHERE id = ?", (feed["id"],))
    ask.db.execute("UPDATE supplies SET amount = amount + ? WHERE id = ?", (feed["amount"], feed["supply_id"]))
    events.add(ask.db, ask.person, "unfed", feed["animal_id"])
    return {}
