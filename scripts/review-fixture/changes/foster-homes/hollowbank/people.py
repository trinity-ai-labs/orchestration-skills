"""The people of the centre, and who is signed in."""

import hashlib
import hmac
import secrets

from . import clock, events, roles, store, tries, values
from .answers import Answer, Refused, missing, refusal
from .routes import route

COOKIE = "hollowbank"
ROUNDS = 60000
SHORTEST = 8


def scramble(secret, salt=None):
    salt = salt or secrets.token_hex(12)
    done = hashlib.pbkdf2_hmac("sha256", secret.encode(), salt.encode(), ROUNDS)
    return salt + "$" + done.hex()


def matches(secret, scrambled):
    salt = scrambled.partition("$")[0]
    return hmac.compare_digest(scramble(secret, salt), scrambled)


def _token_name(token):
    return hashlib.sha256(token.encode()).hexdigest()


def signed_in(db, token):
    """The session a cookie names and its person, or two Nones."""
    if not token:
        return None, None
    session = db.execute("SELECT * FROM sessions WHERE token = ?", (_token_name(token),)).fetchone()
    if not session:
        return None, None
    person = db.execute(
        "SELECT * FROM people WHERE id = ? AND active", (session["person_id"],)
    ).fetchone()
    return (session, person) if person else (None, None)


def start_session(db, person_id, kind="own", tablet=None):
    """Start a session, and return it with its cookie."""
    token = secrets.token_urlsafe(32)
    started = db.execute(
        "INSERT INTO sessions (token, person_id, kind, tablet, started) VALUES (?, ?, ?, ?, ?)",
        (_token_name(token), person_id, kind, tablet, clock.now()),
    ).lastrowid
    session = db.execute("SELECT * FROM sessions WHERE id = ?", (started,)).fetchone()
    return session, cookie(token)


def cookie(token, keep=180 * clock.DAY):
    return "%s=%s; Path=/; HttpOnly; SameSite=Strict; Max-Age=%d" % (COOKIE, token, keep)


def me(session, person):
    return {
        "id": person["id"],
        "name": person["name"],
        "role": person["role"],
        "phone": person["phone"],
        "device": session["kind"],
        "may": roles.all_for(session, person),
    }


@route("GET", "/me")
def who(ask):
    return {"me": me(ask.session, ask.person) if ask.person else None}


@route("POST", "/sign-in")
def sign_in(ask):
    name = values.text(ask.body, "name", "Your name")
    password = values.text(ask.body, "password", "Your password")
    who = "name:" + name.lower()
    if tries.too_many(ask.db, who):
        return refusal("Too many wrong passwords. Wait a quarter of an hour.", 429)
    person = ask.db.execute("SELECT * FROM people WHERE name = ?", (name,)).fetchone()
    if not person or not matches(password, person["password"]):
        tries.failed(ask.db, who)
        return refusal("That name and password do not go together.", 403)
    if not person["active"]:
        return refusal("Your account is switched off. Ask a coordinator.", 403)
    tries.cleared(ask.db, who)
    session, its_cookie = start_session(ask.db, person["id"])
    return Answer({"me": me(session, person)}, cookie=its_cookie)


@route("POST", "/sign-out")
def sign_out(ask):
    if ask.session:
        ask.db.execute("DELETE FROM sessions WHERE id = ?", (ask.session["id"],))
    return Answer({}, cookie=cookie("", 0))


@route("POST", "/screens", "screens")
def become_screen(ask):
    """Turn the browser this came from into a wall screen."""
    session, its_cookie = start_session(ask.db, ask.person["id"], "screen")
    ask.db.execute("DELETE FROM sessions WHERE id = ?", (ask.session["id"],))
    return Answer({"me": me(session, ask.person)}, cookie=its_cookie)


@route("POST", "/mine", "mine")
def change_mine(ask):
    phone = values.text(ask.body, "phone", "Your phone", 30, needed=False)
    ask.db.execute("UPDATE people SET phone = ? WHERE id = ?", (phone, ask.person["id"]))
    return {"phone": phone}


@route("POST", "/mine/password", "mine")
def change_password(ask):
    who = "name:" + ask.person["name"].lower()
    if tries.too_many(ask.db, who):
        return refusal("Too many wrong passwords. Wait a quarter of an hour.", 429)
    if not matches(values.text(ask.body, "old", "The old password"), ask.person["password"]):
        tries.failed(ask.db, who)
        return refusal("The old password is not right.", 403)
    ask.db.execute(
        "UPDATE people SET password = ? WHERE id = ?", (scramble(_new_password(ask.body)), ask.person["id"])
    )
    ask.db.execute(
        "DELETE FROM sessions WHERE person_id = ? AND id != ?", (ask.person["id"], ask.session["id"])
    )
    return {}


def _new_password(body):
    password = values.text(body, "password", "The new password")
    if len(password) < SHORTEST:
        raise Refused("The new password needs at least %d letters." % SHORTEST)
    return password


@route("GET", "/people", "people")
def everybody(ask):
    found = ask.db.execute(
        "SELECT id, name, role, phone, active FROM people ORDER BY active DESC, name COLLATE NOCASE"
    )
    return {"people": store.rows(found), "roles": roles.ROLES}


@route("POST", "/people", "people")
def join(ask):
    name = values.text(ask.body, "name", "The name", 60)
    role = values.choice(ask.body, "role", "The role", roles.ROLES)
    phone = values.text(ask.body, "phone", "The phone", 30, needed=False)
    password = _new_password(ask.body)
    if ask.db.execute("SELECT 1 FROM people WHERE name = ?", (name,)).fetchone():
        raise Refused("Somebody is called that already.", 409)
    ask.db.execute(
        "INSERT INTO people (name, role, phone, password) VALUES (?, ?, ?, ?)",
        (name, role, phone, scramble(password)),
    )
    events.add(ask.db, ask.person, "joined", note="%s as a %s" % (name, role))
    return {}


def _other(ask):
    person = ask.db.execute("SELECT * FROM people WHERE id = ?", (ask.id,)).fetchone()
    if not person:
        raise missing("person")
    if person["id"] == ask.person["id"]:
        raise Refused("Somebody else has to do that for you.")
    return person


@route("POST", "/people/{id}/off", "people")
def switch_off(ask):
    person = _other(ask)
    if ask.db.execute("SELECT 1 FROM placements WHERE person_id = ? AND ended IS NULL", (person["id"],)).fetchone():
        raise Refused("%s still has animals at home. They have to be back first." % person["name"], 409)
    ask.db.execute("UPDATE people SET active = 0 WHERE id = ?", (person["id"],))
    ask.db.execute("DELETE FROM sessions WHERE person_id = ?", (person["id"],))
    events.add(ask.db, ask.person, "switched-off", note=person["name"])
    return {}


@route("POST", "/people/{id}/on", "people")
def switch_on(ask):
    person = _other(ask)
    ask.db.execute("UPDATE people SET active = 1 WHERE id = ?", (person["id"],))
    events.add(ask.db, ask.person, "switched-on", note=person["name"])
    return {}
