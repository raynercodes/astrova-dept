import sqlite3
from pathlib import Path

from fastapi.testclient import TestClient

from app.config import Settings, load_settings
from app.main import create_app


def make_client(db: Path | str) -> TestClient:
    return TestClient(create_app(Settings("dev", (), "INFO", str(db))))


def saved(db: Path) -> list[str]:
    connection = sqlite3.connect(db)
    try:
        return [row[0] for row in connection.execute("SELECT email FROM subscribers")]
    finally:
        connection.close()


def test_signup_is_saved_once_in_lowercase(tmp_path: Path) -> None:
    db = tmp_path / "s.db"
    client = make_client(db)
    first = client.post("/subscribe", json={"email": "Fan@Example.com"})
    again = client.post("/subscribe", json={"email": "fan@example.com"})
    assert first.status_code == again.status_code == 200
    assert first.json() == again.json()  # a repeat looks the same from outside
    assert saved(db) == ["fan@example.com"]


def test_bad_email_is_rejected(tmp_path: Path) -> None:
    response = make_client(tmp_path / "s.db").post("/subscribe", json={"email": "nope"})
    assert response.status_code == 422
    assert response.json()["error"]["code"] == "invalid_request"


def test_bot_is_ignored(tmp_path: Path) -> None:
    db = tmp_path / "s.db"
    body = {"email": "bot@example.com", "website": "http://spam"}
    assert make_client(db).post("/subscribe", json=body).status_code == 200
    assert not db.exists()


def test_signups_are_off_without_a_store() -> None:
    response = make_client("").post("/subscribe", json={"email": "fan@example.com"})
    assert response.status_code == 503


def test_prod_has_no_file_database_by_default(monkeypatch) -> None:
    monkeypatch.setenv("ASTROVA_ENV", "prod")
    monkeypatch.delenv("ASTROVA_SUBSCRIBERS_DB", raising=False)
    assert load_settings().subscribers_db == ""
