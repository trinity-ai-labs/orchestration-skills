"""Due dates for a calendar app."""

import re

from .people import by_calendar_key
from .values import Missing


def _plain(text):
    return re.sub(r"([\\;,])", r"\\\1", " ".join(text.split()))


def calendar(store, key):
    person = by_calendar_key(store, key)
    if person is None:
        raise Missing("no such calendar")
    rows = store.rows(
        "SELECT reports.id, reports.title, reports.due_on, people.flat FROM reports"
        " JOIN people ON people.id = reports.person_id"
        " WHERE reports.state = 'open' AND (reports.person_id = ? OR ?) ORDER BY reports.id",
        person.id, person.desk,
    )
    lines = ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Stairwell//Due dates//EN"]
    for row in rows:
        day = row["due_on"].replace("-", "")
        lines += [
            "BEGIN:VEVENT",
            f"UID:report-{row['id']}@stairwell",
            f"DTSTAMP:{day}T000000Z",
            f"DTSTART;VALUE=DATE:{day}",
            f"SUMMARY:{_plain(row['title'])} ({_plain(row['flat'])})",
            "END:VEVENT",
        ]
    return "\r\n".join(lines + ["END:VCALENDAR", ""])
