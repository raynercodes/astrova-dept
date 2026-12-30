import sqlite3
from contextlib import closing
from pathlib import Path

from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.accounts import COOKIE, SESSION_SECONDS, SqliteAccountStore, account_router
from app.config import Settings
from app.main import create_app

PHRASE = "quiet orbit silver river"  # a made-up test passphrase
LOGIN = {"email": "fan@example.com", "password": PHRASE}


def make_client(tmp_path: Path, environment: str = "dev") -> TestClient:
    settings = Settings(environment, (), "INFO", accounts_db=str(tmp_path / "a.db"))
    return TestClient(create_app(settings), base_url="https://testserver")


def rows(tmp_path: Path, sql: str) -> list[tuple]:
    with closing(sqlite3.connect(tmp_path / "a.db")) as db:
        return db.execute(sql).fetchall()


def test_signup_logs_you_in_and_stores_no_plain_secrets(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    response = client.post("/account/signup", json={"email": "Fan@Example.com", "password": PHRASE})
    assert response.status_code == 201
    assert client.get("/account/me").json() == {"email": "fan@example.com", "name": None}
    stored = rows(tmp_path, "SELECT password_hash FROM accounts")[0][0]
    assert stored.startswith("scrypt$") and PHRASE not in stored
    assert rows(tmp_path, "SELECT token_hash FROM sessions")[0][0] != client.cookies[COOKIE]


def test_cookie_is_locked_down(tmp_path: Path) -> None:
    dev = make_client(tmp_path).post("/account/signup", json=LOGIN).headers["set-cookie"].lower()
    assert "httponly" in dev and "samesite=lax" in dev and "secure" not in dev
    online = make_client(tmp_path, "prod").post("/account/login", json=LOGIN).headers["set-cookie"].lower()
    assert "secure" in online


def test_short_password_is_refused(tmp_path: Path) -> None:
    response = make_client(tmp_path).post("/account/signup", json={**LOGIN, "password": "a" * 7})
    assert response.status_code == 422
    assert "a" * 7 not in response.text  # never echo a password back


def test_second_signup_does_not_replace_the_password(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    client.post("/account/signup", json=LOGIN)
    again = client.post("/account/signup", json={**LOGIN, "password": "someone else entirely"})
    assert again.status_code == 409
    assert client.post("/account/login", json=LOGIN).status_code == 200


def test_wrong_password_and_unknown_email_look_the_same(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    client.post("/account/signup", json=LOGIN)
    wrong = client.post("/account/login", json={**LOGIN, "password": "not it"})
    unknown = client.post("/account/login", json={"email": "who@example.com", "password": "not it"})
    assert wrong.status_code == unknown.status_code == 401
    assert wrong.json() == unknown.json()


def test_guessing_is_cut_off_even_with_the_right_password(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    client.post("/account/signup", json=LOGIN)
    for _ in range(5):
        assert client.post("/account/login", json={**LOGIN, "password": "guess"}).status_code == 401
    assert client.post("/account/login", json=LOGIN).status_code == 429


def test_logout_ends_the_session_for_good(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    client.post("/account/signup", json=LOGIN)
    stolen = client.cookies[COOKIE]
    assert client.post("/account/logout").status_code == 200
    assert client.get("/account/me").json() == {"email": None, "name": None}
    client.cookies.set(COOKIE, stolen)  # replaying the old cookie gets nothing
    assert client.get("/account/me").json() == {"email": None, "name": None}


def test_sessions_expire_and_lockouts_lift(tmp_path: Path) -> None:
    now = [1_000_000.0]
    app = FastAPI()
    app.include_router(account_router(SqliteAccountStore(tmp_path / "a.db"), False, clock=lambda: now[0]))
    client = TestClient(app)
    store = SqliteAccountStore(tmp_path / "a.db")
    client.post("/account/signup", json=LOGIN)
    now[0] += SESSION_SECONDS + 1
    assert client.get("/account/me").json() == {"email": None, "name": None}
    for _ in range(5):
        store.count_attempt("fan@example.com", now[0])
    now[0] += 15 * 60 + 1
    assert client.post("/account/login", json=LOGIN).status_code == 200


def test_accounts_are_off_without_a_database() -> None:
    client = TestClient(create_app(Settings("prod", (), "INFO")))
    response = client.post("/account/signup", json=LOGIN)
    assert response.status_code == 503
    assert response.json()["error"]["code"] == "unavailable"
