"""What people give the centre: money, or something for the store room. Everybody is thanked."""

from . import clock, events, store, values
from .answers import Refused, missing
from .routes import route

PAGE = 20


@route("GET", "/gifts", "gifts")
def every(ask):
    count = ask.db.execute("SELECT COUNT(*) FROM gifts").fetchone()[0]
    pages = max(1, -(-count // PAGE))
    page = min(values.page(ask.query), pages)
    found = ask.db.execute(
        "SELECT gifts.id, gifts.giver, gifts.reach, gifts.pounds, gifts.amount, gifts.at, gifts.thanked,"
        " supplies.name AS supply, supplies.unit, people.name AS thanker FROM gifts"
        " LEFT JOIN supplies ON supplies.id = gifts.supply_id LEFT JOIN people ON people.id = gifts.thanked_by"
        " ORDER BY gifts.thanked IS NOT NULL, gifts.at DESC, gifts.id DESC LIMIT ? OFFSET ?",
        (PAGE, (page - 1) * PAGE),
    )
    year = clock.moment(clock.today()[:4] + "-01-01")
    total = ask.db.execute("SELECT COALESCE(SUM(pounds), 0) FROM gifts WHERE at >= ?", (year,)).fetchone()[0]
    unthanked = ask.db.execute("SELECT COUNT(*) FROM gifts WHERE thanked IS NULL").fetchone()[0]
    return {"gifts": store.rows(found), "page": page, "pages": pages, "this_year": total, "unthanked": unthanked}


def _add(ask, pounds=None, supply=None, amount=None):
    ask.db.execute(
        "INSERT INTO gifts (giver, reach, pounds, supply_id, amount, at) VALUES (?, ?, ?, ?, ?, ?)",
        (
            values.text(ask.body, "giver", "Who gave it", 100),
            values.text(ask.body, "reach", "How to reach them", 200, needed=False),
            pounds, supply["id"] if supply else None, amount, clock.now(),
        ),
    )


@route("POST", "/gifts/money", "gifts")
def money(ask):
    pounds = values.number(ask.body, "pounds", "The amount", 0.01)
    _add(ask, pounds=pounds)
    events.add(ask.db, ask.person, "given", note="£%.2f" % pounds)
    return {}


@route("POST", "/gifts/goods", "gifts")
def goods(ask):
    """Something for the store room, which is in stock from now on."""
    supply = ask.db.execute(
        "SELECT * FROM supplies WHERE id = ?", (values.whole(ask.body, "supply", "What was given"),)
    ).fetchone()
    if not supply:
        raise missing("supply")
    amount = values.number(ask.body, "amount", "How much", 0.01)
    _add(ask, supply=supply, amount=amount)
    ask.db.execute("UPDATE supplies SET amount = amount + ? WHERE id = ?", (amount, supply["id"]))
    events.add(ask.db, ask.person, "given", note="%g %s of %s" % (amount, supply["unit"], supply["name"]))
    return {}


@route("POST", "/gifts/{id}/thanked", "gifts")
def thanked(ask):
    gift = ask.db.execute("SELECT * FROM gifts WHERE id = ?", (ask.id,)).fetchone()
    if not gift:
        raise missing("gift")
    if gift["thanked"]:
        raise Refused("They have been thanked already.", 409)
    ask.db.execute(
        "UPDATE gifts SET thanked = ?, thanked_by = ? WHERE id = ?", (clock.now(), ask.person["id"], gift["id"])
    )
    return {}
