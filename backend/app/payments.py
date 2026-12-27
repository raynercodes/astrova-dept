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


class PaymentGateway(Protocol):
    def create_checkout(self, lines: list[OrderLine], success_url: str, cancel_url: str) -> str:
        """Start a payment and return the address to send the shopper to."""
        ...


class StripeGateway:
    def __init__(self, secret_key: str) -> None:
        self._client = stripe.StripeClient(secret_key)

    def create_checkout(self, lines: list[OrderLine], success_url: str, cancel_url: str) -> str:
        try:
            session = self._client.v1.checkout.sessions.create(params={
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
        return session.url
