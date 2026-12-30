CREATE TABLE doses (
    id INTEGER PRIMARY KEY,
    medicine_id INTEGER NOT NULL REFERENCES medicines (id),
    day TEXT NOT NULL,
    time TEXT NOT NULL,
    person_id INTEGER NOT NULL REFERENCES people (id),
    at INTEGER NOT NULL,
    UNIQUE (medicine_id, day, time)
);

CREATE TABLE feeds (
    id INTEGER PRIMARY KEY,
    animal_id INTEGER NOT NULL REFERENCES animals (id),
    supply_id INTEGER NOT NULL REFERENCES supplies (id),
    amount REAL NOT NULL,
    person_id INTEGER NOT NULL REFERENCES people (id),
    at INTEGER NOT NULL
);
CREATE INDEX feeds_animal ON feeds (animal_id, at);
