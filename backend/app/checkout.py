"""Turn a shopping bag into a payment. The browser says WHAT; the server decides HOW MUCH."""
import logging
import secrets
import time
from collections.abc import Callable

from fastapi import APIRouter, Cookie
from pydantic import BaseModel, ConfigDict, Field

from app.accounts import AccountStore, session_email
from app.errors import InvalidInputError, ServiceUnavailableError
from app.orders import OrderStore, new_order
from app.payments import OrderLine, PaymentGateway
from app.products import ProductStore

logger = logging.getLogger("astrova")


class BagItem(BaseModel):
    # "forbid": a request that tries to send its own price is rejected outright
    model_config = ConfigDict(extra="forbid")

    product_id: str = Field(max_length=64)
    size: str = Field(max_length=30)
    color: str = Field(max_length=30)
    quantity: int = Field(ge=1, le=10)


class CheckoutRequest(BaseModel):
    items: list[BagItem] = Field(min_length=1, max_length=20)


def checkout_router(
    products: ProductStore | None, gateway: PaymentGateway | None, site_url: str,
    accounts: AccountStore | None = None, orders: OrderStore | None = None,
    clock: Callable[[], float] = time.time,
) -> APIRouter:
    router = APIRouter()

    @router.post("/checkout")
    def checkout(body: CheckoutRequest, astrova_session: str = Cookie(default="")) -> dict[str, str]:
        if products is None or gateway is None:
            raise ServiceUnavailableError("Payments aren't connected yet.")
        catalog = {p.id: p for p in products.all()}
        lines: list[OrderLine] = []
        for item in body.items:
            product = catalog.get(item.product_id)
            if product is None or item.size not in product.sizes or item.color not in product.colors:
                raise InvalidInputError("Something in your bag is no longer available. Remove it and try again.")
            # Count every line for the same size and color together, so stock can't be exceeded by splitting
            wanted = sum(
                i.quantity for i in body.items
                if (i.product_id, i.size, i.color) == (item.product_id, item.size, item.color)
            )
            if wanted > product.stock_of(item.size, item.color):
                raise InvalidInputError(f"{product.name} ({item.size} / {item.color}) is sold out or low on stock.")
            lines.append(OrderLine(product.name, f"{item.size} / {item.color}", product.price_cents, item.quantity))
        # Guests can still buy; only a logged-in order goes into a history
        email = session_email(accounts, astrova_session, clock()) if accounts else None
        number = f"AD-{secrets.token_hex(4).upper()}"
        session = gateway.create_checkout(
            lines,
            # Stripe fills in the {CHECKOUT_SESSION_ID} placeholder itself
            success_url=f"{site_url}/checkout/success?session_id={{CHECKOUT_SESSION_ID}}",
            cancel_url=f"{site_url}/cart",
            order_number=number,
            customer_email=email,
        )
        if email and orders:
            try:
                orders.add(new_order(number, session.id, email, lines))
            except Exception:  # a history problem must never stop a sale
                logger.exception("couldn't note order %s", number)
        logger.info("checkout started with %d line(s)", len(lines))
        return {"url": session.url}

    return router
