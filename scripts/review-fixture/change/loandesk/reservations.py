"""Queues for tools."""

from .members import Missing, Refused


def reserve(store, member, tool_id):
    if store.one("SELECT id FROM tools WHERE id = ?", tool_id) is None:
        raise Missing("no such tool")
    allowed = store.one(
        "SELECT tools.id FROM tools JOIN members ON members.id = ?"
        " WHERE tools.id = ? AND tools.required_level <= members.level",
        member.id, tool_id,
    )
    if allowed is None:
        raise Refused("this tool needs a higher level")
    store.insert(
        "INSERT OR IGNORE INTO reservations (member_id, tool_id) VALUES (?, ?)", member.id, tool_id
    )
    place = store.one(
        "SELECT COUNT(*) AS n FROM reservations WHERE tool_id = ? AND id <="
        " (SELECT id FROM reservations WHERE tool_id = ? AND member_id = ?)",
        tool_id, tool_id, member.id,
    )
    return {"tool_id": tool_id, "place": place["n"]}
