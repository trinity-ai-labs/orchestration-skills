"""How much each tool is used."""

from .members import staff_only


def report(store, member, month=None):
    staff_only(member)
    first, last = (month + "-00", month + "-32") if month else ("", "~")
    rows = [
        dict(row)
        for row in store.query(
            "SELECT tools.id, tools.name, COUNT(*) AS loans,"
            " AVG(julianday(returned_at) - julianday(created_at)) AS days"
            " FROM loans JOIN tools ON tools.id = loans.tool_id"
            " WHERE created_at > ? AND created_at < ? GROUP BY tools.id ORDER BY tools.id",
            first, last,
        )
    ]
    borrowed = [row["id"] for row in rows]
    marks = ", ".join("?" * len(borrowed))
    unused = store.query(f"SELECT name FROM tools WHERE id NOT IN ({marks}) ORDER BY id", *borrowed)
    return {
        "tools": [
            {"name": row["name"], "loans": row["loans"], "average_days": round(row["days"], 1)}
            for row in rows
        ],
        "unused": [row["name"] for row in unused],
    }
