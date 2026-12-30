CREATE TABLE people (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE COLLATE NOCASE,
    role TEXT NOT NULL,
    phone TEXT NOT NULL DEFAULT '',
    password TEXT NOT NULL,
    active INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE sessions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    token TEXT NOT NULL UNIQUE,
    person_id INTEGER NOT NULL REFERENCES people (id),
    kind TEXT NOT NULL DEFAULT 'own',
    started INTEGER NOT NULL
);

CREATE TABLE tries (
    who TEXT NOT NULL,
    at INTEGER NOT NULL
);
CREATE INDEX tries_who ON tries (who, at);

CREATE TABLE done (
    person_id INTEGER NOT NULL REFERENCES people (id),
    key TEXT NOT NULL,
    status INTEGER NOT NULL,
    body TEXT NOT NULL,
    at INTEGER NOT NULL,
    PRIMARY KEY (person_id, key)
);

CREATE TABLE wards (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    beds INTEGER NOT NULL,
    position INTEGER NOT NULL
);

CREATE TABLE animals (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    species TEXT NOT NULL,
    about TEXT NOT NULL DEFAULT '',
    found_where TEXT NOT NULL DEFAULT '',
    finder_name TEXT NOT NULL DEFAULT '',
    finder_phone TEXT NOT NULL DEFAULT '',
    ward_id INTEGER REFERENCES wards (id),
    admitted INTEGER NOT NULL,
    left_at INTEGER,
    left_how TEXT,
    revision INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE weights (
    id INTEGER PRIMARY KEY,
    animal_id INTEGER NOT NULL REFERENCES animals (id),
    grams REAL NOT NULL,
    person_id INTEGER NOT NULL REFERENCES people (id),
    at INTEGER NOT NULL
);
CREATE INDEX weights_animal ON weights (animal_id, at);

CREATE TABLE notes (
    id INTEGER PRIMARY KEY,
    animal_id INTEGER NOT NULL REFERENCES animals (id),
    words TEXT NOT NULL,
    person_id INTEGER NOT NULL REFERENCES people (id),
    at INTEGER NOT NULL
);

CREATE TABLE medicines (
    id INTEGER PRIMARY KEY,
    animal_id INTEGER NOT NULL REFERENCES animals (id),
    name TEXT NOT NULL,
    amount REAL NOT NULL,
    unit TEXT NOT NULL,
    times TEXT NOT NULL,
    batch TEXT NOT NULL DEFAULT '',
    until TEXT,
    person_id INTEGER NOT NULL REFERENCES people (id),
    started INTEGER NOT NULL,
    stopped INTEGER
);

CREATE TABLE supplies (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    kind TEXT NOT NULL,
    unit TEXT NOT NULL,
    amount REAL NOT NULL,
    low REAL NOT NULL,
    counted INTEGER NOT NULL
);

CREATE TABLE events (
    id INTEGER PRIMARY KEY,
    kind TEXT NOT NULL,
    animal_id INTEGER REFERENCES animals (id),
    person_id INTEGER NOT NULL REFERENCES people (id),
    changes TEXT NOT NULL DEFAULT '{}',
    note TEXT NOT NULL DEFAULT '',
    at INTEGER NOT NULL
);
CREATE INDEX events_animal ON events (animal_id, id);

CREATE TABLE shifts (
    id INTEGER PRIMARY KEY,
    day TEXT NOT NULL,
    part TEXT NOT NULL,
    person_id INTEGER NOT NULL REFERENCES people (id),
    UNIQUE (day, part, person_id)
);

CREATE TABLE jobs (
    id INTEGER PRIMARY KEY,
    words TEXT NOT NULL,
    due TEXT,
    animal_id INTEGER REFERENCES animals (id),
    made_by INTEGER NOT NULL REFERENCES people (id),
    made INTEGER NOT NULL,
    done_by INTEGER REFERENCES people (id),
    done INTEGER
);

CREATE TABLE appointments (
    id INTEGER PRIMARY KEY,
    animal_id INTEGER NOT NULL REFERENCES animals (id),
    day TEXT NOT NULL,
    time TEXT NOT NULL,
    place TEXT NOT NULL,
    why TEXT NOT NULL,
    outcome TEXT,
    person_id INTEGER NOT NULL REFERENCES people (id)
);

CREATE TABLE gifts (
    id INTEGER PRIMARY KEY,
    giver TEXT NOT NULL,
    reach TEXT NOT NULL DEFAULT '',
    pounds REAL,
    supply_id INTEGER REFERENCES supplies (id),
    amount REAL,
    at INTEGER NOT NULL,
    thanked_by INTEGER REFERENCES people (id),
    thanked INTEGER
);
