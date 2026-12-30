"""What the staff and a fosterer write to each other, one conversation for each placement."""

from . import clock, placements, store, values
from .answers import Refused, missing
from .routes import route

PLACEMENTS = (
    "SELECT placements.id, placements.animal_id, placements.until, placements.ended, animals.name AS animal,"
    " people.name AS person FROM placements"
    " JOIN animals ON animals.id = placements.animal_id JOIN people ON people.id = placements.person_id"
)


def _open_to(person):
    return ("1", ()) if person["role"] != "fosterer" else placements.held_by(person)


def _placement(ask):
    where, given = _open_to(ask.person)
    placement = ask.db.execute(
        "%s WHERE placements.id = ? AND %s" % (PLACEMENTS, where), (ask.id, *given)
    ).fetchone()
    if not placement:
        raise missing("conversation")
    return dict(placement)


@route("GET", "/messages", "messages")
def every(ask):
    """The conversations, those still going first."""
    where, given = _open_to(ask.person)
    found = store.rows(ask.db.execute(
        "%s WHERE %s ORDER BY placements.ended IS NOT NULL, placements.ended DESC, placements.placed DESC LIMIT 50"
        % (PLACEMENTS, where),
        given,
    ))
    for placement in found:
        last = ask.db.execute(
            "SELECT messages.words, messages.at, people.name AS person FROM messages"
            " JOIN people ON people.id = messages.person_id WHERE placement_id = ? ORDER BY messages.id DESC LIMIT 1",
            (placement["id"],),
        ).fetchone()
        placement["last"] = dict(last) if last else None
    return {"placements": found}


@route("GET", "/messages/{id}", "messages")
def thread(ask):
    placement = _placement(ask)
    after = ask.query.get("after", "0")
    found = ask.db.execute(
        "SELECT messages.id, messages.words, messages.at, messages.person_id = ? AS mine, people.name AS person"
        " FROM messages JOIN people ON people.id = messages.person_id"
        " WHERE placement_id = ? AND messages.id > ? ORDER BY messages.id",
        (ask.person["id"], placement["id"], int(after) if after.isdecimal() else 0),
    )
    return {"placement": placement, "messages": store.rows(found)}


@route("POST", "/messages/{id}", "messages")
def write(ask):
    placement = _placement(ask)
    if placement["ended"]:
        raise Refused("%s is back, so this conversation is closed." % placement["animal"], 409)
    ask.db.execute(
        "INSERT INTO messages (placement_id, person_id, words, at) VALUES (?, ?, ?, ?)",
        (placement["id"], ask.person["id"], values.text(ask.body, "words", "The message", 2000), clock.now()),
    )
    return {}
