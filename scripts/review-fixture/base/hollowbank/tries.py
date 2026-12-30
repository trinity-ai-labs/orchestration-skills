"""Count wrong guesses, and stop taking more of them for a while."""

from . import clock

MOST = 5
WITHIN = 15 * 60


def too_many(db, who):
    db.execute("DELETE FROM tries WHERE at <= ?", (clock.now() - WITHIN,))
    count = db.execute("SELECT COUNT(*) FROM tries WHERE who = ?", (who,)).fetchone()[0]
    return count >= MOST


def failed(db, who):
    db.execute("INSERT INTO tries (who, at) VALUES (?, ?)", (who, clock.now()))


def cleared(db, who):
    db.execute("DELETE FROM tries WHERE who = ?", (who,))
