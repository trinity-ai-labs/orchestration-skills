"""The database: opening it, and bringing it up to date."""

import contextlib
import sqlite3
import urllib.request
from pathlib import Path

from . import config

UPGRADES = Path(__file__).resolve().parent / "upgrades"


class CannotOpen(Exception):
    pass


def _path():
    url = config.read()["database_url"]
    if url.startswith("sqlite:///"):
        return url[len("sqlite://"):]
    if url.startswith("https://"):
        return _shared(url)
    raise CannotOpen("HOLLOWBANK_DATABASE_URL has to start with sqlite:/// or https://")


def _shared(url):
    """Work on the shared database, fetched once and kept beside the code."""
    kept = config.ROOT / "var" / "shared.sqlite3"
    if not kept.exists():
        kept.parent.mkdir(exist_ok=True)
        with urllib.request.urlopen(url, timeout=20) as answer:
            kept.write_bytes(answer.read())
    return str(kept)


def connect():
    db = sqlite3.connect(_path(), timeout=15, isolation_level=None)
    db.row_factory = sqlite3.Row
    db.execute("PRAGMA foreign_keys = ON")
    return db


@contextlib.contextmanager
def opened():
    db = connect()
    try:
        yield db
    finally:
        db.close()


@contextlib.contextmanager
def writing(db):
    db.execute("BEGIN IMMEDIATE")
    try:
        yield db
    except BaseException:
        db.execute("ROLLBACK")
        raise
    db.execute("COMMIT")


def upgrade():
    """Run each file in upgrades/ that this database has not had yet."""
    with opened() as db:
        db.execute("PRAGMA journal_mode = WAL")
        db.execute("CREATE TABLE IF NOT EXISTS upgrades (name TEXT PRIMARY KEY)")
        had = {row["name"] for row in db.execute("SELECT name FROM upgrades")}
        for path in sorted(UPGRADES.glob("*.sql")):
            if path.stem not in had:
                db.executescript(
                    "BEGIN;\n%s\nINSERT INTO upgrades (name) VALUES ('%s');\nCOMMIT;"
                    % (path.read_text(encoding="utf-8"), path.stem)
                )


def rows(found):
    return [dict(row) for row in found]


def like(words):
    """Words as a LIKE pattern, for use with ESCAPE '\\'."""
    for mark in ("\\", "%", "_"):
        words = words.replace(mark, "\\" + mark)
    return "%" + words + "%"
