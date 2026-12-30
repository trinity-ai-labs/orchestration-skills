ALTER TABLE people ADD COLUMN pin TEXT;
ALTER TABLE people ADD COLUMN room INTEGER NOT NULL DEFAULT 0;
ALTER TABLE sessions ADD COLUMN tablet INTEGER;

CREATE TABLE placements (
    id INTEGER PRIMARY KEY,
    animal_id INTEGER NOT NULL REFERENCES animals (id),
    person_id INTEGER NOT NULL REFERENCES people (id),
    from_ward INTEGER NOT NULL REFERENCES wards (id),
    until TEXT NOT NULL,
    note TEXT NOT NULL DEFAULT '',
    placed INTEGER NOT NULL,
    ended INTEGER
);
CREATE UNIQUE INDEX placements_now ON placements (animal_id) WHERE ended IS NULL;

CREATE TABLE covers (
    id INTEGER PRIMARY KEY,
    person_id INTEGER NOT NULL REFERENCES people (id),
    cover_id INTEGER NOT NULL REFERENCES people (id),
    first TEXT NOT NULL,
    last TEXT NOT NULL
);

CREATE TABLE messages (
    id INTEGER PRIMARY KEY,
    placement_id INTEGER NOT NULL REFERENCES placements (id),
    person_id INTEGER NOT NULL REFERENCES people (id),
    words TEXT NOT NULL,
    at INTEGER NOT NULL
);
CREATE INDEX messages_placement ON messages (placement_id, id);
