"""Filing, taking and finishing reports."""

from .people import desk_only
from .values import Clash, Missing, Problem, Refused

SHOWN = (
    "SELECT reports.*, filer.name AS filed_by, filer.flat, holder.name AS held_by,"
    " kinds.label AS kind_label"
    " FROM reports JOIN people AS filer ON filer.id = reports.person_id"
    " JOIN kinds ON kinds.name = reports.kind"
    " LEFT JOIN people AS holder ON holder.id = reports.holder_id"
)


def listing(store, person):
    return store.rows(
        SHOWN + " WHERE NOT reports.private OR reports.person_id = ? OR ?"
        " ORDER BY reports.id DESC",
        person.id, person.desk,
    )


def visible(store, person, report_id):
    report = store.one(SHOWN + " WHERE reports.id = ?", report_id)
    if report is None or (
        report["private"] and report["person_id"] != person.id and not person.desk
    ):
        raise Missing("no such report")
    return report


def note(store, person, report_id, said):
    """Add a line to a report's history."""
    store.insert(
        "INSERT INTO events (report_id, person_id, said) VALUES (?, ?, ?)",
        report_id, person.id, said,
    )


def history(store, person, report_id):
    visible(store, person, report_id)
    return store.rows(
        "SELECT events.id, events.said, events.at, people.name FROM events"
        " JOIN people ON people.id = events.person_id WHERE report_id = ? ORDER BY events.id",
        report_id,
    )


def file(store, person, kind, title, detail, private):
    found = store.one("SELECT days FROM kinds WHERE name = ?", kind)
    if found is None:
        raise Problem("no such kind of report")
    with store.transaction():
        report_id = store.insert(
            "INSERT INTO reports (person_id, kind, title, detail, private, due_on)"
            " VALUES (?, ?, ?, ?, ?, date('now', ?))",
            person.id, kind, title, detail, private, f"+{found['days']} days",
        )
        note(store, person, report_id, "filed it")
    return visible(store, person, report_id)


def take(store, person, report_id):
    desk_only(person)
    visible(store, person, report_id)
    with store.transaction():
        if not store.changed(
            "UPDATE reports SET holder_id = ?, revision = revision + 1"
            " WHERE id = ? AND state = 'open' AND holder_id IS NULL",
            person.id, report_id,
        ):
            raise Clash("somebody has it already, or it is no longer open")
        note(store, person, report_id, "took it")
    return visible(store, person, report_id)


def finish(store, person, report_id):
    desk_only(person)
    visible(store, person, report_id)
    with store.transaction():
        if not store.changed(
            "UPDATE reports SET state = 'done', revision = revision + 1"
            " WHERE id = ? AND state = 'open' AND holder_id = ?",
            report_id, person.id,
        ):
            raise Clash("it is not yours to finish, or it is no longer open")
        note(store, person, report_id, "finished it")
    return visible(store, person, report_id)


def set_private(store, person, report_id, private):
    if visible(store, person, report_id)["person_id"] != person.id:
        raise Refused("only the person who filed it does this")
    with store.transaction():
        if store.changed(
            "UPDATE reports SET private = ?, revision = revision + 1"
            " WHERE id = ? AND private <> ?",
            private, report_id, private,
        ):
            note(store, person, report_id, "made it private" if private else "made it public")
    return visible(store, person, report_id)


def edit(store, person, report_id, title, detail, revision):
    if visible(store, person, report_id)["person_id"] != person.id:
        desk_only(person)
    with store.transaction():
        if not store.changed(
            "UPDATE reports SET title = ?, detail = ?, revision = revision + 1"
            " WHERE id = ? AND state = 'open' AND revision = ?",
            title, detail, report_id, revision,
        ):
            raise Clash("somebody changed it meanwhile: close this and open it again")
        note(store, person, report_id, "edited it")
    return visible(store, person, report_id)


def withdraw(store, person, report_id, why):
    if visible(store, person, report_id)["person_id"] != person.id:
        raise Refused("only the person who filed it does this")
    with store.transaction():
        if not store.changed(
            "UPDATE reports SET state = 'withdrawn', revision = revision + 1"
            " WHERE id = ? AND state = 'open'",
            report_id,
        ):
            raise Clash("it is no longer open")
        note(store, person, report_id, f"withdrew it: {why}" if why else "withdrew it")
    return visible(store, person, report_id)
