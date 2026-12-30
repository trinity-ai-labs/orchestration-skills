"""What is new to a person, and what happens to the reports they follow."""

from .reports import visible

LATEST = 20


def with_follows(store, person, reports):
    followed = {
        row["report_id"]
        for row in store.rows("SELECT report_id FROM follows WHERE person_id = ?", person.id)
    }
    return [{**report, "following": report["id"] in followed} for report in reports]


def follow(store, person, report_id, on):
    if on:
        visible(store, person, report_id)
        store.insert(
            "INSERT OR IGNORE INTO follows (person_id, report_id, after_id)"
            " SELECT ?, ?, COALESCE(MAX(id), 0) FROM events",
            person.id, report_id,
        )
    else:
        store.changed(
            "DELETE FROM follows WHERE person_id = ? AND report_id = ?", person.id, report_id
        )
    return {"following": on}


def latest(store, person):
    """What others did to the reports a person follows, since they followed them."""
    return store.rows(
        "SELECT events.id, events.said, events.at, people.name, reports.title"
        " FROM follows JOIN reports ON reports.id = follows.report_id"
        " JOIN events ON events.report_id = follows.report_id AND events.id > follows.after_id"
        " JOIN people ON people.id = events.person_id"
        " WHERE follows.person_id = ? AND events.person_id <> follows.person_id"
        " ORDER BY events.id DESC LIMIT ?",
        person.id, LATEST,
    )


def seen(store, person):
    row = store.one("SELECT upto FROM seen WHERE person_id = ?", person.id)
    return {"upto": row["upto"] if row else 0}


def mark_seen(store, person, upto):
    store.insert(
        "INSERT INTO seen (person_id, upto) VALUES (?, ?)"
        " ON CONFLICT (person_id) DO UPDATE SET upto = MAX(upto, excluded.upto)",
        person.id, upto,
    )
    return seen(store, person)
