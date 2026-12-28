"""Payments go through Stripe's hosted page: card numbers never touch our servers."""
from dataclasses import dataclass
from typing import Protocol

import stripe

from app.errors import ServiceUnavailableError


@dataclass(frozen=True)
class OrderLine:
    """One priced line. Built from OUR catalog, never from what the browser says."""

    name: str
    details: str
    unit_amount_cents: int
    quantity: int


@dataclass(frozen=True)
class CheckoutSession:
    id: str
    url: str  # where the shopper goes to pay


@dataclass(frozen=True)
class PaymentStatus:
    state: str  # "paid", "open" (not finished yet) or "expired"
    total_cents: int = 0


class PaymentGateway(Protocol):
    def create_checkout(
        self, lines: list[OrderLine], success_url: str, cancel_url: str,
        order_number: str, customer_email: str | None = None,
    ) -> CheckoutSession: ...

    def payment_status(self, session_id: str) -> PaymentStatus: ...


class StripeGateway:
    def __init__(self, secret_key: str) -> None:
        self._client = stripe.StripeClient(secret_key)

    def create_checkout(
        self, lines: list[OrderLine], success_url: str, cancel_url: str,
        order_number: str, customer_email: str | None = None,
    ) -> CheckoutSession:
        # Fills in the email box on Stripe's page for someone who is logged in
        prefill = {"customer_email": customer_email} if customer_email else {}
        try:
            session = self._client.v1.checkout.sessions.create(params={
                **prefill,
                # Puts our order number on the payment, so you can find it in the Stripe dashboard
                "payment_intent_data": {
                    "description": f"Order {order_number}",
                    "metadata": {"order_number": order_number},
                },
                "mode": "payment",
                "line_items": [
                    {
                        "quantity": line.quantity,
                        "price_data": {
                            "currency": "usd",
                            "unit_amount": line.unit_amount_cents,
                            "product_data": {"name": line.name, "description": line.details},
                        },
                    }
                    for line in lines
                ],
                "shipping_address_collection": {"allowed_countries": ["US"]},
                "success_url": success_url,
                "cancel_url": cancel_url,
            })
        except stripe.StripeError as exc:
            # Stripe's own message can contain account details, so it isn't passed to shoppers
            raise ServiceUnavailableError("Checkout isn't available right now.") from exc
        if not session.url:
            raise ServiceUnavailableError("Checkout isn't available right now.")
        return CheckoutSession(session.id, session.url)

    def payment_status(self, session_id: str) -> PaymentStatus:
        try:
            session = self._client.v1.checkout.sessions.retrieve(session_id)
        except stripe.StripeError as exc:
            raise ServiceUnavailableError("Couldn't check that payment right now.") from exc
        if session.payment_status == "paid":
            return PaymentStatus("paid", session.amount_total or 0)
        return PaymentStatus("expired" if session.status == "expired" else "open")
