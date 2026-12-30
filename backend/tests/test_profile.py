import sqlite3
from contextlib import closing
from datetime import date
from pathlib import Path

from fastapi.testclient import TestClient

from app.accounts import SqliteAccountStore, age_on
from app.config import Settings
from app.main import create_app

LOGIN = {"email": "fan@example.com", "password": "orbit-88"}
ADULT = {"name": "  Sam   Rivers ", "birthday": "1995-04-02"}


def make_client(tmp_path: Path) -> TestClient:
    return TestClient(create_app(Settings("dev", (), "INFO", accounts_db=str(tmp_path / "a.db"))))


def saved(tmp_path: Path) -> list[tuple]:
    with closing(sqlite3.connect(tmp_path / "a.db")) as db:
        return db.execute("SELECT email, name, birthday FROM accounts").fetchall()


def child() -> str:
    return date(date.today().year - 10, 1, 1).isoformat()


def test_signup_then_name_and_birthday(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    assert client.post("/account/signup", json=LOGIN).json() == {"email": "fan@example.com", "name": None}
    response = client.post("/account/profile", json=ADULT)
    assert response.json() == {"email": "fan@example.com", "name": "Sam Rivers"}
    assert saved(tmp_path) == [("fan@example.com", "Sam Rivers", "1995-04-02")]
    assert "birthday" not in client.get("/account/me").text
    assert client.post("/account/profile", json=ADULT).status_code == 422  # saved once


def test_under_13_keeps_nothing_and_cannot_retry(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    client.post("/account/signup", json=LOGIN)
    response = client.post("/account/profile", json={"name": "Kid", "birthday": child()})
    assert response.status_code == 403
    assert response.json()["error"]["code"] == "too_young"
    assert saved(tmp_path) == []
    assert client.get("/account/me").json() == {"email": None, "name": None}
    again = client.post("/account/signup", json=LOGIN)
    assert again.status_code == 403
    assert saved(tmp_path) == []


def test_bad_details_are_refused(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    assert client.post("/account/profile", json=ADULT).status_code == 401
    client.post("/account/signup", json=LOGIN)
    for bad in ({"name": "   "}, {"birthday": "1800-01-01"}, {"birthday": "2999-01-01"}, {"birthday": "soon"}):
        assert client.post("/account/profile", json={**ADULT, **bad}).status_code == 422
    assert saved(tmp_path) == [("fan@example.com", None, None)]


def test_the_13th_birthday_counts() -> None:
    assert age_on(date(2013, 12, 30), date(2026, 12, 29)) == 12
    assert age_on(date(2013, 12, 29), date(2026, 12, 29)) == 13


def test_an_older_database_gains_the_new_columns(tmp_path: Path) -> None:
    with closing(sqlite3.connect(tmp_path / "a.db")) as db, db:
        db.execute("CREATE TABLE accounts (email TEXT PRIMARY KEY, password_hash TEXT NOT NULL, "
                   "created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)")
        db.execute("INSERT INTO accounts (email, password_hash) VALUES ('old@example.com', 'x')")
    account = SqliteAccountStore(tmp_path / "a.db").find("old@example.com")
    assert account is not None and account.name is None
