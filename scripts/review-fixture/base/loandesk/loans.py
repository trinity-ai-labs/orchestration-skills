"""Borrowing and returning."""

import datetime

from .members import Missing, Refused

LOAN_DAYS = 7


def now():
    return datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None)


def tools(store):
    return [dict(row) for row in store.query("SELECT * FROM tools ORDER BY id")]


def loans(store, member):
    rows = store.query(
        "SELECT * FROM loans WHERE ? OR member_id = ? ORDER BY id", member.staff, member.id
    )
    return [dict(row) for row in rows]


def find_loan(store, loan_id):
    loan = store.one("SELECT * FROM loans WHERE id = ?", loan_id)
    if loan is None:
        raise Missing("no such loan")
    return loan


def borrow(store, member, tool_id):
    tool = store.one("SELECT * FROM tools WHERE id = ?", tool_id)
    if tool is None:
        raise Missing("no such tool")
    if int(tool["required_level"]) > member.level:
        raise Refused("this tool needs a higher level")
    with store.transaction():
        if not store.changed(
            "UPDATE tools SET on_shelf = on_shelf - 1 WHERE id = ? AND on_shelf > 0", tool_id
        ):
            raise Refused("none on the shelf")
        due_on = (now() + datetime.timedelta(days=LOAN_DAYS)).date().isoformat()
        loan_id = store.insert(
            "INSERT INTO loans (member_id, tool_id, due_on) VALUES (?, ?, ?)",
            member.id, tool_id, due_on,
        )
    return dict(find_loan(store, loan_id))


def give_back(store, member, loan_id):
    loan = find_loan(store, loan_id)
    if loan["member_id"] != member.id and not member.staff:
        raise Refused("not your loan")
    with store.transaction():
        if store.changed(
            "UPDATE loans SET returned_at = CURRENT_TIMESTAMP WHERE id = ? AND returned_at IS NULL",
            loan_id,
        ):
            store.changed(
                "UPDATE tools SET on_shelf = on_shelf + 1 WHERE id = ?", loan["tool_id"]
            )
    return dict(find_loan(store, loan_id))
