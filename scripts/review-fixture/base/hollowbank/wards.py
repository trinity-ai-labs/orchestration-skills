"""The wards. An animal in one takes up a bed."""

from . import store
from .answers import Refused, missing
from .routes import route


@route("GET", "/wards", "wards.read")
def every(ask):
    return {"wards": listed(ask.db)}


def listed(db):
    return store.rows(db.execute(
        "SELECT wards.id, wards.name, wards.beds, COUNT(animals.id) AS taken FROM wards"
        " LEFT JOIN animals ON animals.ward_id = wards.id"
        " GROUP BY wards.id ORDER BY wards.position"
    ))


def put(db, animal_id, ward_id):
    """Give an animal a bed in a ward, and say the ward's name."""
    ward = next((ward for ward in listed(db) if ward["id"] == ward_id), None)
    if not ward:
        raise missing("ward")
    if ward["taken"] >= ward["beds"]:
        raise Refused("%s is full." % ward["name"], 409)
    db.execute("UPDATE animals SET ward_id = ? WHERE id = ?", (ward_id, animal_id))
    return ward["name"]


def give_up_bed(db, animal_id):
    db.execute("UPDATE animals SET ward_id = NULL WHERE id = ?", (animal_id,))
