CREATE TABLE people (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    flat TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('resident', 'caretaker', 'manager')),
    salt BLOB NOT NULL,
    password BLOB NOT NULL,
    calendar_key TEXT NOT NULL UNIQUE
);
CREATE TABLE sessions (
    token TEXT PRIMARY KEY,
    person_id INTEGER NOT NULL REFERENCES people (id)
);
CREATE TABLE kinds (
    name TEXT PRIMARY KEY,
    label TEXT NOT NULL,
    days INTEGER NOT NULL
);
CREATE TABLE reports (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    person_id INTEGER NOT NULL REFERENCES people (id),
    kind TEXT NOT NULL REFERENCES kinds (name),
    title TEXT NOT NULL,
    detail TEXT NOT NULL,
    private INTEGER NOT NULL,
    state TEXT NOT NULL DEFAULT 'open',
    holder_id INTEGER REFERENCES people (id),
    due_on TEXT NOT NULL,
    revision INTEGER NOT NULL DEFAULT 1
);
CREATE TABLE events (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    report_id INTEGER NOT NULL REFERENCES reports (id),
    person_id INTEGER NOT NULL REFERENCES people (id),
    said TEXT NOT NULL,
    at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
