"""Where newsletter signups are kept.

The route only knows the `SubscriberStore` shape, so moving from SQLite (local)
to DynamoDB (AWS) later means writing one new class, not changing the route.
"""
import secrets
import sqlite3
from contextlib import closing
from dataclasses import dataclass
from pathlib import Path
from typing import Protocol


@dataclass(frozen=True)
class Subscriber:
    email: str
    token: str  # goes in their unsubscribe link, so the address never appears in a URL


class SubscriberStore(Protocol):
    def add(self, email: str) -> bool:
        """Save an email. Returns False if it was already on the list."""
        ...

    def counts_by_day(self) -> dict[str, int]:
        """Signups per UTC day, as {"YYYY-MM-DD": count}. No addresses."""
        ...

    def all(self) -> list[Subscriber]:
        """Everyone on the list, newest first."""
        ...

    def remove(self, email: str) -> None: ...

    def remove_token(self, token: str) -> None: ...


class SqliteSubscriberStore:
    """Local development store: one file, nothing to install."""

    def __init__(self, path: Path) -> None:
        self._path = path

    def add(self, email: str) -> bool:
        # closing() closes the connection; `with db` commits the transaction
        with closing(self._connect()) as db, db:
            # The ? placeholder keeps user input out of the SQL itself (no injection)
            cursor = db.execute("INSERT OR IGNORE INTO subscribers (email) VALUES (?)", (email,))
            return cursor.rowcount == 1

    def counts_by_day(self) -> dict[str, int]:
        with closing(self._connect()) as db:
            rows = db.execute("SELECT date(created_at), COUNT(*) FROM subscribers GROUP BY 1")
            return dict(rows.fetchall())

    def all(self) -> list[Subscriber]:
        with closing(self._connect()) as db, db:
            # People who signed up before tokens existed get one now
            for (email,) in db.execute("SELECT email FROM subscribers WHERE token IS NULL").fetchall():
                db.execute("UPDATE subscribers SET token = ? WHERE email = ?", (secrets.token_urlsafe(24), email))
            rows = db.execute("SELECT email, token FROM subscribers ORDER BY created_at DESC, email")
            return [Subscriber(email, token) for email, token in rows.fetchall()]

    def remove(self, email: str) -> None:
        with closing(self._connect()) as db, db:
            db.execute("DELETE FROM subscribers WHERE email = ?", (email,))

    def remove_token(self, token: str) -> None:
        with closing(self._connect()) as db, db:
            db.execute("DELETE FROM subscribers WHERE token = ?", (token,))

    def _connect(self) -> sqlite3.Connection:
        db = sqlite3.connect(self._path)
        db.execute(
            "CREATE TABLE IF NOT EXISTS subscribers ("
            "email TEXT PRIMARY KEY, "
            "created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)"
        )
        # Added later, so an existing database gets the column here
        if "token" not in {row[1] for row in db.execute("PRAGMA table_info(subscribers)")}:
            db.execute("ALTER TABLE subscribers ADD COLUMN token TEXT")
        return db
