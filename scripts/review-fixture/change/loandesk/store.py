"""The database: one SQLite file, opened in place or fetched from where it is served."""

import contextlib
import pathlib
import sqlite3
import tempfile
import urllib.request

SCHEMA = """
CREATE TABLE IF NOT EXISTS members (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    token TEXT NOT NULL UNIQUE,
    level TEXT NOT NULL,
    staff INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE IF NOT EXISTS tools (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    required_level TEXT NOT NULL,
    on_shelf INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS loans (
    id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL REFERENCES members (id),
    tool_id INTEGER NOT NULL REFERENCES tools (id),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    due_on TEXT NOT NULL,
    returned_at TEXT
);
CREATE TABLE IF NOT EXISTS extensions (
    id INTEGER PRIMARY KEY,
    loan_id INTEGER NOT NULL REFERENCES loans (id)
);
CREATE TABLE IF NOT EXISTS reservations (
    id INTEGER PRIMARY KEY,
    member_id INTEGER NOT NULL REFERENCES members (id),
    tool_id INTEGER NOT NULL REFERENCES tools (id),
    UNIQUE (member_id, tool_id)
);
CREATE TABLE IF NOT EXISTS charges (
    loan_id INTEGER PRIMARY KEY REFERENCES loans (id),
    cents INTEGER NOT NULL
);
"""


def connect(url):
    if url.startswith("sqlite:///"):
        path = url[len("sqlite:///"):]
    else:
        path = str(pathlib.Path(tempfile.mkdtemp()) / "loandesk.sqlite3")
        urllib.request.urlretrieve(url, path)
    return Store(path)


class Store:
    def __init__(self, path):
        self._connection = sqlite3.connect(path, isolation_level=None)
        self._connection.row_factory = sqlite3.Row
        self._connection.executescript(SCHEMA)
        self._cursor = self._connection.cursor()

    def query(self, sql, *values):
        """Run a statement and return its rows as they are read."""
        return self._cursor.execute(sql, values)

    def one(self, sql, *values):
        return self.query(sql, *values).fetchone()

    def insert(self, sql, *values):
        return self.query(sql, *values).lastrowid

    def changed(self, sql, *values):
        """Run a statement and return how many rows it changed."""
        return self.query(sql, *values).rowcount

    @contextlib.contextmanager
    def transaction(self):
        self._connection.execute("BEGIN IMMEDIATE")
        try:
            yield
        except BaseException:
            self._connection.execute("ROLLBACK")
            raise
        self._connection.execute("COMMIT")
