CREATE TABLE follows (
    person_id INTEGER NOT NULL REFERENCES people (id),
    report_id INTEGER NOT NULL REFERENCES reports (id),
    after_id INTEGER NOT NULL,
    PRIMARY KEY (person_id, report_id)
);
CREATE TABLE seen (
    person_id INTEGER PRIMARY KEY REFERENCES people (id),
    upto INTEGER NOT NULL
);
