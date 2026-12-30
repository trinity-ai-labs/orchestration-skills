"""How the centre stands today."""

from . import clock, store, supplies, wards
from .routes import route

WEIGH_EVERY = 3 * clock.DAY


def unweighed(db):
    """Animals in care that nobody has weighed lately."""
    return store.rows(db.execute(
        "SELECT animals.id, animals.name, animals.species, MAX(weights.at) AS weighed FROM animals"
        " JOIN weights ON weights.animal_id = animals.id WHERE animals.left_at IS NULL"
        " GROUP BY animals.id HAVING MAX(weights.at) < ? ORDER BY weighed",
        (clock.now() - WEIGH_EVERY,),
    ))


@route("GET", "/overview", "overview")
def today(ask):
    week = clock.now() - 7 * clock.DAY
    count = lambda where, *given: ask.db.execute(  # noqa: E731
        "SELECT COUNT(*) FROM animals WHERE " + where, given
    ).fetchone()[0]
    return {
        "in_care": count("left_at IS NULL"),
        "fostered": count("id IN (SELECT animal_id FROM placements WHERE ended IS NULL)"),
        "admitted": count("admitted >= ?", week),
        "released": count("left_how = 'was released' AND left_at >= ?", week),
        "wards": wards.listed(ask.db),
        "unweighed": unweighed(ask.db),
        "short": [supply for supply in supplies.listed(ask.db) if supply["short"]],
    }
