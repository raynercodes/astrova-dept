from datetime import date
from pathlib import Path

from fastapi.testclient import TestClient

from app.config import Settings
from app.main import create_app
from app.orders import SqliteOrderStore, new_order
from app.payments import OrderLine
from app.subscribers import SqliteSubscriberStore

LOGIN = {"email": "fan@example.com", "password": "orbit-88"}
FAN = {"email": "fan@example.com"}
KEY = {"Authorization": "Bearer admin-pass"}


def setup(tmp_path: Path) -> tuple[TestClient, SqliteOrderStore, SqliteSubscriberStore]:
    orders = SqliteOrderStore(tmp_path / "a.db")
    subscribers = SqliteSubscriberStore(tmp_path / "s.db")
    settings = Settings("dev", (), "INFO", admin_password="admin-pass", accounts_db=str(tmp_path / "a.db"))
    client = TestClient(create_app(settings, store=subscribers, orders=orders))
    client.post("/account/signup", json=LOGIN)
    client.post("/account/profile", json={"name": "Sam", "birthday": "1995-04-02"})
    subscribers.add("fan@example.com")
    orders.add(new_order("AD-1", "cs_1", "fan@example.com", [OrderLine("Tee", "M", 4800, 1)]))
    orders.mark_paid("cs_1", 4800)
    return client, orders, subscribers


def test_every_route_needs_the_admin_password(tmp_path: Path) -> None:
    client, *_ = setup(tmp_path)
    assert client.get("/admin/accounts").status_code == 401
    for action in ("orders", "signout", "delete"):
        assert client.post(f"/admin/accounts/{action}", json=FAN).status_code == 401
    wrong = {"Authorization": "Bearer nope"}
    assert client.post("/admin/accounts/delete", json=FAN, headers=wrong).status_code == 401
    assert client.get("/account/data").status_code == 200  # nothing happened


def test_lists_accounts_without_password_hashes(tmp_path: Path) -> None:
    client, *_ = setup(tmp_path)
    response = client.get("/admin/accounts", headers=KEY)
    [account] = response.json()["accounts"]
    assert account["email"] == "fan@example.com" and account["name"] == "Sam"
    assert account["on_email_list"] is True and len(account["joined"]) == 10
    assert "scrypt" not in response.text
    assert response.headers["cache-control"] == "no-store"


def test_shows_orders(tmp_path: Path) -> None:
    client, *_ = setup(tmp_path)
    [order] = client.post("/admin/accounts/orders", json=FAN, headers=KEY).json()["orders"]
    assert order["number"] == "AD-1"


def test_edit_keeps_the_customers_own_birthday_change(tmp_path: Path) -> None:
    client, *_ = setup(tmp_path)
    change = {**FAN, "name": "Sam R", "birthday": "1994-04-02"}
    assert client.post("/admin/accounts/update", json=change, headers=KEY).status_code == 200
    data = client.get("/account/data").json()
    assert (data["name"], data["birthday"], data["can_change_birthday"]) == ("Sam R", "1994-04-02", True)


def test_edit_refuses_an_under_13_birthday(tmp_path: Path) -> None:
    client, *_ = setup(tmp_path)
    young = {**FAN, "name": "Sam", "birthday": date(date.today().year - 8, 1, 1).isoformat()}
    assert client.post("/admin/accounts/update", json=young, headers=KEY).status_code == 422
    assert client.get("/account/data").json()["birthday"] == "1995-04-02"


def test_sign_out_ends_their_session(tmp_path: Path) -> None:
    client, *_ = setup(tmp_path)
    assert client.post("/admin/accounts/signout", json=FAN, headers=KEY).status_code == 200
    assert client.get("/account/data").status_code == 401
    assert client.post("/account/login", json=LOGIN).status_code == 200


def test_delete_removes_everything(tmp_path: Path) -> None:
    client, orders, subscribers = setup(tmp_path)
    assert client.post("/admin/accounts/delete", json=FAN, headers=KEY).status_code == 200
    assert client.get("/admin/accounts", headers=KEY).json() == {"accounts": []}
    assert orders.for_email("fan@example.com") == [] and subscribers.all() == []
    assert client.post("/account/login", json=LOGIN).status_code == 401
    assert client.post("/admin/accounts/delete", json=FAN, headers=KEY).status_code == 404
