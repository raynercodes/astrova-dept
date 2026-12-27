"""Where newsletter signups are kept.

The route only knows the `SubscriberStore` shape, so moving from SQLite (local)
to DynamoDB (AWS) later means writing one new class, not changing the route.
"""
import sqlite3
from contextlib import closing
from pathlib import Path
from typing import Protocol


class SubscriberStore(Protocol):
    def add(self, email: str) -> bool:
        """Save an email. Returns False if it was already on the list."""
        ...

    def counts_by_day(self) -> dict[str, int]:
        """Signups per UTC day, as {"YYYY-MM-DD": count}. No addresses."""
        ...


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

    def _connect(self) -> sqlite3.Connection:
        db = sqlite3.connect(self._path)
        db.execute(
            "CREATE TABLE IF NOT EXISTS subscribers ("
            "email TEXT PRIMARY KEY, "
            "created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)"
        )
        return db
