"""What has to be done around the centre, and who did it."""

from . import animals, clock, store, values
from .answers import Refused, missing
from .routes import route

SHOWN_DONE = 40

LIST = (
    "SELECT jobs.id, jobs.words, jobs.due, jobs.made, jobs.done, jobs.animal_id, animals.name AS animal,"
    " maker.name AS maker, doer.name AS doer, jobs.done_by FROM jobs"
    " JOIN people AS maker ON maker.id = jobs.made_by"
    " LEFT JOIN people AS doer ON doer.id = jobs.done_by"
    " LEFT JOIN animals ON animals.id = jobs.animal_id"
)


@route("GET", "/jobs", "jobs.read")
def every(ask):
    """Those still open, the most pressing first, or the last ones done."""
    if ask.query.get("state") == "done":
        found = ask.db.execute(
            LIST + " WHERE jobs.done IS NOT NULL ORDER BY jobs.done DESC, jobs.id DESC LIMIT ?", (SHOWN_DONE,)
        )
    else:
        found = ask.db.execute(LIST + " WHERE jobs.done IS NULL ORDER BY jobs.due IS NULL, jobs.due, jobs.id")
    return {"jobs": store.rows(found), "today": clock.today()}


@route("POST", "/jobs", "jobs.write")
def add(ask):
    words = values.text(ask.body, "words", "What has to be done", 300)
    due = values.day(ask.body, "due", "The day", needed=False)
    if due and due < clock.today():
        raise Refused("That day has gone by.")
    animal_id = None
    if ask.body.get("animal"):
        animal_id = animals.find_in_care(ask.db, ask.person, values.whole(ask.body, "animal", "The animal"))["id"]
    ask.db.execute(
        "INSERT INTO jobs (words, due, animal_id, made_by, made) VALUES (?, ?, ?, ?, ?)",
        (words, due, animal_id, ask.person["id"], clock.now()),
    )
    return {}


def _job(ask):
    job = ask.db.execute(LIST + " WHERE jobs.id = ?", (ask.id,)).fetchone()
    if not job:
        raise missing("job")
    return job


@route("POST", "/jobs/{id}/done", "jobs.write")
def finish(ask):
    job = _job(ask)
    if job["done"]:
        raise Refused("%s has done that already." % job["doer"], 409)
    ask.db.execute("UPDATE jobs SET done = ?, done_by = ? WHERE id = ?", (clock.now(), ask.person["id"], job["id"]))
    return {}


@route("POST", "/jobs/{id}/open", "jobs.write")
def reopen(ask):
    job = _job(ask)
    if job["done"]:
        ask.db.execute("UPDATE jobs SET done = NULL, done_by = NULL WHERE id = ?", (job["id"],))
    return {}


@route("POST", "/jobs/{id}/drop", "jobs.drop")
def drop(ask):
    """Take a job off the list that nobody has to do any more."""
    job = _job(ask)
    if job["done"]:
        raise Refused("That is done, and stays on the list of what was.", 409)
    ask.db.execute("DELETE FROM jobs WHERE id = ?", (job["id"],))
    return {}
