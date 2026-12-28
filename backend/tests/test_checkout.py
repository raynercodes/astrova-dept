from pathlib import Path
from typing import Any

import pytest
import stripe
from fastapi.testclient import TestClient

from app.config import Settings, load_settings
from app.errors import ServiceUnavailableError
from app.main import create_app
from app.payments import CheckoutSession, OrderLine, PaymentStatus, StripeGateway
from app.products import ProductInput, SqliteProductStore, new_product


class FakeGateway:
    def __init__(self) -> None:
        self.calls: list[tuple[list[OrderLine], str, str]] = []

    def create_checkout(
        self, lines: list[OrderLine], success_url: str, cancel_url: str,
        order_number: str, customer_email: str | None = None,
    ) -> CheckoutSession:
        self.calls.append((lines, success_url, cancel_url))
        return CheckoutSession(f"cs_{len(self.calls)}", "https://checkout.stripe.com/c/test")

    def payment_status(self, session_id: str) -> PaymentStatus:
        return PaymentStatus("open")


def setup(tmp_path: Path) -> tuple[TestClient, FakeGateway, str]:
    store = SqliteProductStore(tmp_path / "c.db")
    data = ProductInput(name="Tee", department="men", category="t-shirts", price="48.00", sizes=["M"], colors=["Black"], stock=5)
    product = new_product(data, ["x.webp"])
    store.add(product)
    gateway = FakeGateway()
    app = create_app(Settings("dev", (), "INFO"), products=store, gateway=gateway)
    return TestClient(app), gateway, product.id


def item(product_id: str, **changes: Any) -> dict[str, Any]:
    return {"product_id": product_id, "size": "M", "color": "Black", "quantity": 2, **changes}


def test_prices_come_from_the_catalog(tmp_path: Path) -> None:
    client, gateway, pid = setup(tmp_path)
    response = client.post("/checkout", json={"items": [item(pid)]})
    assert response.json() == {"url": "https://checkout.stripe.com/c/test"}
    lines, success, cancel = gateway.calls[0]
    assert lines == [OrderLine("Tee", "M / Black", 4800, 2)]
    assert success == "http://localhost:5173/checkout/success?session_id={CHECKOUT_SESSION_ID}"
    assert cancel == "http://localhost:5173/cart"


def test_tampered_or_stale_bags_are_refused(tmp_path: Path) -> None:
    client, gateway, pid = setup(tmp_path)
    bad = [
        item(pid, price_cents=1),
        item(pid, quantity=0),
        item(pid, quantity=11),
        item(pid, size="XXL"),
        item(pid, color="Pink"),
        item("gone"),
    ]
    for entry in bad:
        assert client.post("/checkout", json={"items": [entry]}).status_code == 422, entry
    assert client.post("/checkout", json={"items": []}).status_code == 422
    assert gateway.calls == []


def test_checkout_is_off_without_a_stripe_key(tmp_path: Path) -> None:
    app = create_app(Settings("dev", (), "INFO", catalog_db=str(tmp_path / "c.db")))
    response = TestClient(app).post("/checkout", json={"items": [item("a")]})
    assert response.status_code == 503


def test_development_refuses_live_keys(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("ASTROVA_ENV", "dev")
    monkeypatch.setenv("STRIPE_SECRET_KEY", "sk_live_abc")
    with pytest.raises(ValueError):
        load_settings()
    monkeypatch.setenv("STRIPE_SECRET_KEY", "sk_test_abc")
    assert "sk_test_abc" not in repr(load_settings())


def test_stripe_is_asked_correctly_and_its_errors_are_hidden(monkeypatch: pytest.MonkeyPatch) -> None:
    gateway = StripeGateway("sk_test_x")
    sent: dict[str, Any] = {}

    def create(params: dict[str, Any]) -> Any:
        sent.update(params)
        raise stripe.StripeError("account acct_123 is restricted")

    monkeypatch.setattr(gateway._client.v1.checkout.sessions, "create", create)
    with pytest.raises(ServiceUnavailableError) as error:
        gateway.create_checkout([OrderLine("Tee", "M / Black", 4800, 1)], "https://a/s", "https://a/c", "AD-1")
    assert "acct_123" not in error.value.message
    assert sent["line_items"][0]["price_data"]["unit_amount"] == 4800
    assert sent["mode"] == "payment"
    assert sent["payment_intent_data"]["metadata"] == {"order_number": "AD-1"}
    assert "customer_email" not in sent


def test_cannot_buy_more_than_is_in_stock(tmp_path: Path) -> None:
    client, gateway, pid = setup(tmp_path)  # 5 in stock
    for items in ([item(pid, quantity=6)], [item(pid, quantity=3), item(pid, quantity=3)]):
        response = client.post("/checkout", json={"items": items})
        assert response.status_code == 422
        assert "sold out or low" in response.json()["error"]["message"]
    assert gateway.calls == []
