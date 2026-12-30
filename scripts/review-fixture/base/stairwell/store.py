"""The database: one SQLite file, opened in place or fetched from where it is served."""

import contextlib
import pathlib
import sqlite3
import tempfile
import urllib.request

UPGRADES = pathlib.Path(__file__).resolve().parent / "upgrades"


def locate(url):
    """Return the path of the database file behind an address."""
    if url.startswith("sqlite:///"):
        return url[len("sqlite://"):]
    path = str(pathlib.Path(tempfile.mkdtemp()) / "stairwell.sqlite3")
    urllib.request.urlretrieve(url, path)
    return path


class Store:
    """One connection. Every request opens its own."""

    def __init__(self, path):
        self._connection = sqlite3.connect(path, isolation_level=None, timeout=10)
        self._connection.row_factory = sqlite3.Row

    def close(self):
        self._connection.close()

    def upgrade(self):
        self._connection.execute("CREATE TABLE IF NOT EXISTS upgrades (name TEXT PRIMARY KEY)")
        done = {row["name"] for row in self.rows("SELECT name FROM upgrades")}
        for path in sorted(UPGRADES.glob("*.sql")):
            if path.stem not in done:
                self._connection.executescript(
                    f"BEGIN; {path.read_text()} INSERT INTO upgrades VALUES ('{path.stem}'); COMMIT;"
                )

    def rows(self, sql, *values):
        return [dict(row) for row in self._connection.execute(sql, values)]

    def one(self, sql, *values):
        found = self.rows(sql, *values)
        return found[0] if found else None

    def insert(self, sql, *values):
        return self._connection.execute(sql, values).lastrowid

    def changed(self, sql, *values):
        """Run a statement and return how many rows it changed."""
        return self._connection.execute(sql, values).rowcount

    @contextlib.contextmanager
    def transaction(self):
        self._connection.execute("BEGIN IMMEDIATE")
        try:
            yield
        except BaseException:
            self._connection.execute("ROLLBACK")
            raise
        self._connection.execute("COMMIT")
