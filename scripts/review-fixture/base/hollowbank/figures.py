"""Send the year's figures to the regional wildlife register."""

import json
import sys
import urllib.request

from . import clock, config, store

REGISTER = "https://register.example.invalid/centres/hollowbank/figures"


def gather(db, year):
    first, last = clock.moment("%d-01-01" % year), clock.moment("%d-01-01" % (year + 1))
    figures = {}
    for row in db.execute(
        "SELECT species, COUNT(*) AS admitted, SUM(COALESCE(left_how, '') = 'was released') AS released"
        " FROM animals WHERE admitted >= ? AND admitted < ? GROUP BY species",
        (first, last),
    ):
        figures[row["species"]] = {"admitted": row["admitted"], "released": row["released"]}
    return figures


def send():
    key = config.read()["register_key"]
    if not key:
        print("HOLLOWBANK_REGISTER_KEY is not set.", file=sys.stderr)
        return 1
    year = int(clock.today()[:4])
    store.upgrade()
    with store.opened() as db:
        body = json.dumps({"year": year, "figures": gather(db, year)}).encode()
    request = urllib.request.Request(
        REGISTER, body, {"Authorization": "Bearer " + key, "Content-Type": "application/json"}
    )
    with urllib.request.urlopen(request, timeout=20) as answer:
        print("The register answered %d." % answer.status)
    return 0
