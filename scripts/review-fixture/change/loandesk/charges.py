"""What late loans cost."""

from .members import staff_only

CENTS_PER_WEEK = 150


def charge_late(store, member):
    staff_only(member)
    count = total = 0
    with store.transaction():
        for loan in store.query(
            "SELECT id, CAST(julianday(date('now')) - julianday(due_on) AS INTEGER) AS days_late"
            " FROM loans WHERE returned_at IS NULL AND due_on < date('now') ORDER BY id"
        ):
            cents = -(-loan["days_late"] // 7) * CENTS_PER_WEEK
            store.insert(
                "INSERT INTO charges (loan_id, cents) VALUES (?, ?)"
                " ON CONFLICT (loan_id) DO UPDATE SET cents = excluded.cents",
                loan["id"], cents,
            )
            count += 1
            total += cents
    return {"charged": count, "cents": total}
