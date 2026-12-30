"""Sample members, tools and loans."""

MEMBERS = [
    (1, "Ada", "ada-token", 2, 0),
    (2, "Ben", "ben-token", 9, 0),
    (3, "Cam", "cam-token", 12, 1),
]
TOOLS = [
    (1, "Cordless drill", 1, 3),
    (2, "Table saw", 3, 2),
    (3, "Laser cutter", 10, 1),
    (4, "Orbital sander", 1, 3),
]
# member, tool, borrowed, due and returned, each a number of days from today
LOANS = [
    (1, 1, -30, -23, -26),
    (2, 2, -24, -17, -18),
    (1, 1, -20, -13, None),
    (2, 1, -16, -9, None),
    (2, 2, -12, -5, None),
    (2, 4, -2, 5, None),
]


def fill(store):
    with store.transaction():
        for member in MEMBERS:
            store.insert("INSERT INTO members VALUES (?, ?, ?, ?, ?)", *member)
        for tool in TOOLS:
            store.insert("INSERT INTO tools VALUES (?, ?, ?, ?)", *tool)
        for member_id, tool_id, borrowed, due, returned in LOANS:
            store.insert(
                "INSERT INTO loans (member_id, tool_id, created_at, due_on, returned_at)"
                " VALUES (?, ?, datetime('now', ?), date('now', ?), datetime('now', ?))",
                member_id, tool_id, f"{borrowed} days", f"{due} days",
                None if returned is None else f"{returned} days",
            )
