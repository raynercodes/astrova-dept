from datetime import date
from pathlib import Path

from fastapi.testclient import TestClient

from app.config import Settings
from app.main import create_app
from app.orders import SqliteOrderStore, new_order
from app.payments import OrderLine
from app.subscribers import SqliteSubscriberStore

LOGIN = {"email": "fan@example.com", "password": "orbit-88"}
ME = {"name": "Sam", "birthday": "1995-04-02"}


def setup(tmp_path: Path) -> tuple[TestClient, SqliteOrderStore, SqliteSubscriberStore]:
    orders = SqliteOrderStore(tmp_path / "a.db")
    subscribers = SqliteSubscriberStore(tmp_path / "s.db")
    settings = Settings("dev", (), "INFO", accounts_db=str(tmp_path / "a.db"))
    client = TestClient(create_app(settings, store=subscribers, orders=orders))
    client.post("/account/signup", json=LOGIN)
    client.post("/account/profile", json=ME)
    subscribers.add("fan@example.com")
    subscribers.add("other@example.com")
    orders.add(new_order("AD-1", "cs_1", "fan@example.com", [OrderLine("Tee", "M", 4800, 1)]))
    return client, orders, subscribers


def emails(subscribers: SqliteSubscriberStore) -> set[str]:
    return {person.email for person in subscribers.all()}


def test_shows_what_is_held_without_the_password(tmp_path: Path) -> None:
    client, *_ = setup(tmp_path)
    assert client.get("/account/data").json() == {
        "email": "fan@example.com", "name": "Sam", "birthday": "1995-04-02", "can_change_birthday": True}


def test_birthday_can_be_corrected_once(tmp_path: Path) -> None:
    client, *_ = setup(tmp_path)
    renamed = client.post("/account/details", json={**ME, "name": "Sam R"}).json()
    assert renamed["name"] == "Sam R" and renamed["can_change_birthday"]
    assert client.post("/account/details", json={**ME, "birthday": "1995-04-03"}).json()["can_change_birthday"] is False
    assert client.post("/account/details", json={**ME, "birthday": "1995-04-04"}).status_code == 422
    assert client.post("/account/details", json={"name": "S", "birthday": "1995-04-03"}).status_code == 200


def test_correcting_to_under_13_erases_everything(tmp_path: Path) -> None:
    client, orders, subscribers = setup(tmp_path)
    young = date(date.today().year - 8, 1, 1).isoformat()
    assert client.post("/account/details", json={**ME, "birthday": young}).status_code == 403
    assert client.get("/account/data").status_code == 401
    assert orders.for_email("fan@example.com") == []
    assert emails(subscribers) == {"other@example.com"}


def test_stop_emails_only_removes_your_own(tmp_path: Path) -> None:
    client, _, subscribers = setup(tmp_path)
    assert client.post("/account/unsubscribe").status_code == 200
    assert emails(subscribers) == {"other@example.com"}


def test_delete_needs_the_password_then_removes_it_all(tmp_path: Path) -> None:
    client, orders, subscribers = setup(tmp_path)
    assert client.post("/account/delete", json={"password": "wrong"}).status_code == 422
    assert client.get("/account/data").status_code == 200
    assert client.post("/account/delete", json={"password": LOGIN["password"]}).status_code == 200
    assert client.get("/account/me").json() == {"email": None, "name": None}
    assert orders.for_email("fan@example.com") == []
    assert emails(subscribers) == {"other@example.com"}
    client.post("/account/signup", json=LOGIN)  # the same address again starts empty
    assert orders.for_email("fan@example.com") == []


def test_everything_needs_a_login(tmp_path: Path) -> None:
    client, *_ = setup(tmp_path)
    client.post("/account/logout")
    assert client.get("/account/data").status_code == 401
    assert client.post("/account/details", json=ME).status_code == 401
    assert client.post("/account/unsubscribe").status_code == 401
    assert client.post("/account/delete", json={"password": "x"}).status_code == 401
