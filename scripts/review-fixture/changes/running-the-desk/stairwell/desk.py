"""What the desk does: urgent reports, handing over, and who may sign in."""

from .people import desk_only, manager_only
from .reports import note, visible
from .values import Clash, Missing, Problem


def staff(store, person):
    """Everybody a report can be handed to."""
    desk_only(person)
    return store.rows(
        "SELECT id, name FROM people WHERE role <> 'resident' AND active ORDER BY name"
    )


def mark_urgent(store, person, report_id, urgent):
    desk_only(person)
    visible(store, person, report_id)
    with store.transaction():
        if store.changed(
            "UPDATE reports SET urgent = ?, revision = revision + 1 WHERE id = ? AND urgent <> ?",
            urgent, report_id, urgent,
        ):
            note(store, person, report_id, "marked it urgent" if urgent else "marked it not urgent")
    return visible(store, person, report_id)


def hand_over(store, person, report_id, to_id, message):
    desk_only(person)
    visible(store, person, report_id)
    with store.transaction():
        to = store.one(
            "SELECT id, name FROM people WHERE id = ? AND role <> 'resident' AND active", to_id
        )
        if to is None:
            raise Problem("choose somebody at the desk")
        if not store.changed(
            "UPDATE reports SET holder_id = ?, revision = revision + 1"
            " WHERE id = ? AND state = 'open' AND holder_id IS NOT ?",
            to["id"], report_id, to["id"],
        ):
            raise Clash("they have it already, or it is no longer open")
        said = f"handed it to {to['name']}"
        note(store, person, report_id, f"{said}: {message}" if message else said)
    return visible(store, person, report_id)


def everybody(store, person):
    manager_only(person)
    return store.rows("SELECT id, name, flat, role, active FROM people ORDER BY name")


def switch(store, person, other_id, active):
    """Switch a person on or off."""
    manager_only(person)
    if other_id == person.id:
        raise Problem("you cannot switch yourself off")
    with store.transaction():
        if not store.changed("UPDATE people SET active = ? WHERE id = ?", active, other_id):
            raise Missing("no such person")
        if not active:
            store.changed("DELETE FROM sessions WHERE person_id = ?", other_id)
            for held in store.rows(
                "SELECT id FROM reports WHERE holder_id = ? AND state = 'open'", other_id
            ):
                store.changed(
                    "UPDATE reports SET holder_id = NULL, revision = revision + 1 WHERE id = ?",
                    held["id"],
                )
                note(store, person, held["id"], "put it back with nobody")
    return everybody(store, person)
