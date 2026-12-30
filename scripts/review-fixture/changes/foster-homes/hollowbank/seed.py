"""Fill an empty database with sample people, wards and animals."""

import json
import sys

from . import clock, store
from .people import scramble

PEOPLE = (
    ("Nora", "coordinator", "01632 960101", "nora-hollow"),
    ("Idris", "nurse", "01632 960102", "idris-hollow"),
    ("Priya", "volunteer", "01632 960103", "priya-hollow"),
    ("Omar", "volunteer", "01632 960104", "omar-hollow"),
    ("Femi", "fosterer", "01632 960105", "femi-hollow"),
    ("Grete", "fosterer", "01632 960106", "grete-hollow"),
    ("Hugo", "fosterer", "01632 960107", "hugo-hollow"),
)

PINS = (("Nora", "4071"), ("Priya", "2963"), ("Omar", "5380"))

ROOMS = (("Femi", 3), ("Grete", 2), ("Hugo", 1))

# Animal, fosterer, the ward it came from, days since it went, days until it comes back, days since it came back, note
PLACEMENTS = (
    ("Thistle", "Femi", "Burrow", 30, -10, 10, "Dry cat biscuits only."),
    ("Tansy", "Femi", "Burrow", 6, 8, None, "Lights out by nine, and no milk."),
    ("Clover", "Grete", "Nursery", 2, 12, None, "Hay in the morning, greens at night."),
)

MESSAGES = (
    ("Thistle", "Nora", "Thank you for taking him. When could we look at the run?"),
    ("Thistle", "Femi", "Any evening. We are away until Friday: the side gate sticks, and the key is under the blue pot."),
    ("Thistle", "Nora", "Found it, thank you. He looks well."),
    ("Tansy", "Femi", "She has settled in the shed and eats everything."),
    ("Tansy", "Idris", "Good. Weigh her on Sunday, please."),
    ("Clover", "Grete", "Is chicory all right for her?"),
)

WARDS = (("Intake", 4), ("Nursery", 6), ("Burrow", 8), ("Aviary", 8), ("Pond room", 3))

# Name, species, ward (None once it has left), days since it came, weights newest last, where, finder, phone
ANIMALS = (
    ("Bramble", "Hedgehog", "Burrow", 21, (312, 340, 371, 402), "Back garden, Mill Lane", "J. Harrow", "01632 960201"),
    ("Pip", "Hedgehog", "Nursery", 9, (88, 97, 110), "Allotments, Cutler Road", "S. Okafor", "01632 960202"),
    ("Sorrel", "Fox", "Intake", 3, (1420, 1455), "Canal towpath", "Lock keeper", "01632 960203"),
    ("Juniper", "Tawny owl", "Aviary", 16, (402, 398, 405), "Verge of the bypass", "D. Lindqvist", "01632 960204"),
    ("Flint", "Jackdaw", "Aviary", 12, (212, 220, 226), "School roof", "Caretaker, St Anne's", "01632 960205"),
    ("Moss", "Mallard", "Pond room", 6, (980, 1010), "Weir below the bridge", "", ""),
    ("Reed", "Mallard", "Pond room", 6, (940, 968), "Weir below the bridge", "", ""),
    ("Willow", "Rabbit", "Nursery", 11, (140, 171, 199), "Playing field", "M. Castell", "01632 960206"),
    ("Clover", "Rabbit", "Nursery", 11, (133, 160, 184), "Playing field", "M. Castell", "01632 960206"),
    ("Tansy", "Hedgehog", "Burrow", 34, (420, 466, 512, 559), "Railway cutting", "T. Aldous", "01632 960207"),
    ("Rook", "Rook", "Aviary", 5, (415, 422), "Car park, Hill Street", "P. Nakamura", "01632 960208"),
    ("Hazel", "Dormouse", "Nursery", 8, (14, 15, 17), "Nest box 14, Long Wood", "Woodland trust warden", "01632 960209"),
    ("Birch", "Badger", "Intake", 2, (7900,), "Lay-by on the moor road", "K. Rahimi", "01632 960210"),
    ("Teasel", "Goldfinch", "Aviary", 4, (15, 16), "Conservatory, Elm Close", "V. Petrov", "01632 960211"),
    ("Nettle", "Hedgehog", "Burrow", 19, (290, 322, 349), "Bonfire heap, scout hut", "Scout leader", "01632 960212"),
    ("Sedge", "Moorhen", "Pond room", 7, (260, 274), "Golf course", "Greenkeeper", "01632 960213"),
    ("Fern", "Roe deer", None, 40, (5200, 5600, 6100), "Quarry fence", "L. Baptiste", "01632 960214"),
    ("Ash", "Buzzard", None, 55, (860, 902, 930), "Under the pylon", "", ""),
    ("Thistle", "Hedgehog", None, 62, (380, 455, 610), "Cattle grid", "R. Vance", "01632 960215"),
)

# Animal, medicine, amount, unit, times, batch, days since it began, days left (None for no end)
MEDICINES = (
    ("Bramble", "Wormer", 0.4, "ml", "08:00", "HB-2291", 5, 4),
    ("Bramble", "Painkiller", 0.15, "ml", "08:00,20:00", "HB-2307", 2, 3),
    ("Sorrel", "Antibiotic", 1.5, "ml", "08:00,20:00", "HB-2310", 2, 5),
    ("Juniper", "Eye drops", 2, "drops", "09:00,14:00,19:00", "HB-2288", 6, None),
    ("Moss", "Antibiotic", 0.8, "ml", "10:00", "HB-2310", 3, 4),
    ("Hazel", "Glucose", 3, "drops", "07:00,13:00,21:00", "", 4, None),
    ("Nettle", "Wormer", 0.35, "ml", "08:00", "HB-2291", 3, 2),
)

NOTES = (
    ("Bramble", "Idris", "Wound on the left flank is dry. Keep the bedding short."),
    ("Bramble", "Priya", "Ate everything overnight."),
    ("Sorrel", "Idris", "Limping less. No visitors in Intake, please."),
    ("Juniper", "Nora", "Blinks on both sides now."),
    ("Hazel", "Omar", "Torpid until about noon, then lively."),
)

SUPPLIES = (
    ("Puppy milk powder", "Food", "g", 1850, 1000),
    ("Cat biscuits", "Food", "g", 6200, 2500),
    ("Mealworms", "Food", "g", 740, 800),
    ("Day-old chicks", "Food", "pieces", 46, 30),
    ("Duck pellets", "Food", "g", 9100, 3000),
    ("Meadow hay", "Bedding", "kg", 38, 10),
    ("Towels", "Bedding", "pieces", 64, 40),
    ("Newspaper", "Bedding", "kg", 7, 8),
    ("Disposable gloves", "Cleaning", "pairs", 410, 200),
    ("Disinfectant", "Cleaning", "l", 9.5, 4),
    ("Syringes, 1 ml", "Clinic", "pieces", 132, 60),
    ("Saline", "Clinic", "ml", 2400, 1000),
)

CALLS = (("Tansy", "T. Aldous on 01632 960207: glad to hear of the weight, would like to be there for the release"),)


# Days from today, shift, people
SHIFTS = (
    (-2, "morning", "Priya Omar"), (-1, "morning", "Idris Priya"), (-1, "afternoon", "Omar"), (-1, "night", "Idris"),
    (0, "morning", "Idris Priya"), (0, "afternoon", "Omar Nora"), (0, "night", "Idris"),
    (1, "morning", "Omar"), (1, "afternoon", "Priya Nora"), (2, "morning", "Idris Omar"), (3, "night", "Idris"),
)

# What, animal, days until it is due, who asked, hours ago, who did it
JOBS = (
    ("Mend the latch on the second flight pen", None, 0, "Idris", 30, None),
    ("Weigh the feed bins", None, 3, "Nora", 50, None),
    ("Fresh branches for the perch", "Juniper", None, "Priya", 20, None),
    ("Look for the missing leather glove", None, None, "Omar", 90, None),
    ("Scrub the pond filter", None, -1, "Nora", 72, "Omar"),
    ("Change the heat lamp", "Hazel", -2, "Idris", 60, "Priya"),
)

# Animal, days from today, time, where, why, how it went
APPOINTMENTS = (
    ("Sorrel", 2, "11:30", "Fellgate Veterinary Hospital", "X-ray of the left foreleg", None),
    ("Juniper", 5, "09:15", "Fellgate Veterinary Hospital", "Second look at the right eye", None),
    ("Bramble", -9, "14:00", "Fellgate Veterinary Hospital", "Stitches", "Four stitches, out again in ten days."),
)

# Who, how to reach them, pounds, supply, amount, days ago, who gave thanks
GIFTS = (
    ("A. Whitlock", "9 Tanner Row", 40, None, None, 2, None),
    ("Cutler Road School", "The school office", 128.5, None, None, 6, "Nora"),
    ("Moor Edge Farm", "01632 960220", None, "Meadow hay", 12, 4, None),
    ("Somebody at the gate", "", 5, None, None, 11, "Nora"),
)


def _id(db, table, name):
    return db.execute("SELECT id FROM %s WHERE name = ?" % table, (name,)).fetchone()["id"]


def _event(db, kind, animal_id, person, note, at, changes=None):
    db.execute(
        "INSERT INTO events (kind, animal_id, person_id, changes, note, at) VALUES (?, ?, ?, ?, ?, ?)",
        (kind, animal_id, _id(db, "people", person), json.dumps(changes or {}), note, at),
    )


def _people_and_wards(db):
    for name, role, phone, password in PEOPLE:
        db.execute(
            "INSERT INTO people (name, role, phone, password) VALUES (?, ?, ?, ?)",
            (name, role, phone, scramble(password)),
        )
    for position, (name, beds) in enumerate(WARDS, 1):
        db.execute("INSERT INTO wards (name, beds, position) VALUES (?, ?, ?)", (name, beds, position))


def _animals(db, now):
    for name, species, ward, days, grams, where, finder, phone in sorted(ANIMALS, key=lambda each: -each[3]):
        came = now - days * clock.DAY
        animal_id = db.execute(
            "INSERT INTO animals (name, species, found_where, finder_name, finder_phone, ward_id, admitted)"
            " VALUES (?, ?, ?, ?, ?, ?, ?)",
            (name, species, where, finder, phone, _id(db, "wards", ward) if ward else None, came),
        ).lastrowid
        _event(db, "admitted", animal_id, "Idris", ward or "Intake", came)
        step = (days * clock.DAY - 10 * 60 * 60) // max(1, len(grams) - 1)
        for index, each in enumerate(grams):
            at = came + index * step
            db.execute(
                "INSERT INTO weights (animal_id, grams, person_id, at) VALUES (?, ?, ?, ?)",
                (animal_id, each, _id(db, "people", ("Idris", "Priya", "Omar")[index % 3]), at),
            )
        if not ward:
            left = now - 5 * clock.DAY
            db.execute(
                "UPDATE animals SET left_at = ?, left_how = 'was released' WHERE id = ?", (left, animal_id)
            )
            _event(db, "left", animal_id, "Nora", "was released", left)


def _foster_homes(db, now):
    for name, pin in PINS:
        db.execute("UPDATE people SET pin = ? WHERE name = ?", (scramble(pin), name))
    for name, room in ROOMS:
        db.execute("UPDATE people SET room = ? WHERE name = ?", (room, name))
    for animal, person, ward, since, until, back, note in PLACEMENTS:
        animal_id = _id(db, "animals", animal)
        placed = now - since * clock.DAY
        db.execute(
            "INSERT INTO placements (animal_id, person_id, from_ward, until, note, placed, ended)"
            " VALUES (?, ?, ?, ?, ?, ?, ?)",
            (
                animal_id, _id(db, "people", person), _id(db, "wards", ward),
                clock.days_from(clock.today(), until), note, placed,
                None if back is None else now - back * clock.DAY,
            ),
        )
        db.execute("UPDATE animals SET ward_id = NULL WHERE id = ?", (animal_id,))
        _event(db, "placed", animal_id, "Nora", person, placed)
    for index, (animal, person, words) in enumerate(MESSAGES):
        placement = db.execute(
            "SELECT * FROM placements WHERE animal_id = ?", (_id(db, "animals", animal),)
        ).fetchone()
        db.execute(
            "INSERT INTO messages (placement_id, person_id, words, at) VALUES (?, ?, ?, ?)",
            (placement["id"], _id(db, "people", person), words, placement["placed"] + (index + 1) * 60 * 60),
        )


def _care(db, now):
    for animal, name, amount, unit, times, batch, since, days in MEDICINES:
        db.execute(
            "INSERT INTO medicines (animal_id, name, amount, unit, times, batch, until, person_id, started)"
            " VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
            (
                _id(db, "animals", animal), name, amount, unit, times, batch,
                None if days is None else clock.days_from(clock.today(), days),
                _id(db, "people", "Idris"), now - since * clock.DAY,
            ),
        )
    for index, (animal, person, words) in enumerate(NOTES):
        db.execute(
            "INSERT INTO notes (animal_id, words, person_id, at) VALUES (?, ?, ?, ?)",
            (_id(db, "animals", animal), words, _id(db, "people", person), now - (30 - index * 5) * 60 * 60),
        )
    for animal, note in CALLS:
        _event(db, "called", _id(db, "animals", animal), "Nora", note, now - 4 * clock.DAY)


def _supplies(db, now):
    for name, kind, unit, amount, low in SUPPLIES:
        db.execute(
            "INSERT INTO supplies (name, kind, unit, amount, low, counted) VALUES (?, ?, ?, ?, ?, ?)",
            (name, kind, unit, amount, low, now - 2 * clock.DAY),
        )


def _days(db, now):
    today = clock.today()
    for days, part, names in SHIFTS:
        for name in names.split():
            db.execute(
                "INSERT INTO shifts (day, part, person_id) VALUES (?, ?, ?)",
                (clock.days_from(today, days), part, _id(db, "people", name)),
            )
    for words, animal, due, maker, hours, doer in JOBS:
        db.execute(
            "INSERT INTO jobs (words, due, animal_id, made_by, made, done_by, done) VALUES (?, ?, ?, ?, ?, ?, ?)",
            (
                words, None if due is None else clock.days_from(today, due),
                _id(db, "animals", animal) if animal else None, _id(db, "people", maker), now - hours * 60 * 60,
                _id(db, "people", doer) if doer else None, now - hours * 20 * 60 if doer else None,
            ),
        )
    for animal, days, time, place, why, outcome in APPOINTMENTS:
        db.execute(
            "INSERT INTO appointments (animal_id, day, time, place, why, outcome, person_id) VALUES (?, ?, ?, ?, ?, ?, ?)",
            (_id(db, "animals", animal), clock.days_from(today, days), time, place, why, outcome, _id(db, "people", "Idris")),
        )
    for giver, reach, pounds, supply, amount, days, thanker in GIFTS:
        at = now - days * clock.DAY
        db.execute(
            "INSERT INTO gifts (giver, reach, pounds, supply_id, amount, at, thanked_by, thanked)"
            " VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
            (
                giver, reach, pounds, _id(db, "supplies", supply) if supply else None, amount, at,
                _id(db, "people", thanker) if thanker else None, at + clock.DAY if thanker else None,
            ),
        )


def run():
    store.upgrade()
    with store.opened() as db, store.writing(db):
        if db.execute("SELECT 1 FROM people").fetchone():
            print("This database has people in it already.", file=sys.stderr)
            return 1
        now = clock.now()
        _people_and_wards(db)
        _animals(db, now)
        _foster_homes(db, now)
        _care(db, now)
        _supplies(db, now)
        _days(db, now)
    print("Seeded.")
    return 0
