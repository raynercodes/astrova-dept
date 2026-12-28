from pathlib import Path

from fastapi.testclient import TestClient

from app.config import Settings
from app.errors import ServiceUnavailableError
from app.main import create_app
from app.payments import CheckoutSession, OrderLine, PaymentStatus
from app.products import ProductInput, SqliteProductStore, new_product


class Stripe:
    """Stands in for Stripe: each test says what happened to the payment."""

    def __init__(self) -> None:
        self.status: PaymentStatus | None = PaymentStatus("open")
        self.emails: list[str | None] = []
        self.numbers: list[str] = []

    def create_checkout(
        self, lines: list[OrderLine], success_url: str, cancel_url: str,
        order_number: str, customer_email: str | None = None,
    ) -> CheckoutSession:
        self.emails.append(customer_email)
        self.numbers.append(order_number)
        return CheckoutSession(f"cs_{len(self.numbers)}", "https://checkout.stripe.com/c/test")

    def payment_status(self, session_id: str) -> PaymentStatus:
        if self.status is None:
            raise ServiceUnavailableError("Stripe is down")
        return self.status


def setup(tmp_path: Path) -> tuple[TestClient, TestClient, Stripe, dict]:
    store = SqliteProductStore(tmp_path / "c.db")
    data = ProductInput(name="Tee", department="men", category="t-shirts", price="48.00", sizes=["M"], colors=["Black"], stock=5)
    product = new_product(data, ["x.webp"])
    store.add(product)
    stripe = Stripe()
    settings = Settings("dev", (), "INFO", accounts_db=str(tmp_path / "a.db"))
    app = create_app(settings, products=store, gateway=stripe)
    bag = {"items": [{"product_id": product.id, "size": "M", "color": "Black", "quantity": 2}]}
    return TestClient(app), TestClient(app), stripe, bag


def sign_up(client: TestClient, email: str) -> None:
    assert client.post("/account/signup", json={"email": email, "password": "orbit-88"}).status_code == 201


def orders(client: TestClient) -> list[dict]:
    return client.get("/account/orders").json()["orders"]


def test_an_order_appears_only_once_it_is_paid(tmp_path: Path) -> None:
    client, _, stripe, bag = setup(tmp_path)
    sign_up(client, "fan@example.com")
    client.post("/checkout", json=bag)
    assert stripe.emails == ["fan@example.com"]
    assert orders(client) == []  # still on Stripe's page
    stripe.status = PaymentStatus("paid", 9600)
    [order] = orders(client)
    assert order["number"] == stripe.numbers[0] and order["total_cents"] == 9600
    assert order["items"][0]["name"] == "Tee" and "session_id" not in order
    stripe.status = None  # once confirmed, Stripe isn't needed again
    assert len(orders(client)) == 1


def test_nobody_else_sees_it_and_guests_are_not_recorded(tmp_path: Path) -> None:
    client, other, stripe, bag = setup(tmp_path)
    stripe.status = PaymentStatus("paid", 9600)
    other.post("/checkout", json=bag)  # a guest
    sign_up(client, "fan@example.com")
    client.post("/checkout", json=bag)
    sign_up(other, "else@example.com")
    assert orders(other) == []
    assert len(orders(client)) == 1
    assert stripe.emails == [None, "fan@example.com"]


def test_abandoned_checkouts_are_dropped_and_outages_hide_nothing_paid(tmp_path: Path) -> None:
    client, _, stripe, bag = setup(tmp_path)
    sign_up(client, "fan@example.com")
    client.post("/checkout", json=bag)
    stripe.status = PaymentStatus("paid", 9600)
    orders(client)
    client.post("/checkout", json=bag)
    stripe.status = None
    assert len(orders(client)) == 1
    stripe.status = PaymentStatus("expired")
    assert len(orders(client)) == 1
    stripe.status = PaymentStatus("paid", 9600)
    assert len(orders(client)) == 1  # the expired one is gone for good


def test_orders_need_a_login(tmp_path: Path) -> None:
    client, *_ = setup(tmp_path)
    assert client.get("/account/orders").status_code == 401
