"""Turn a shopping bag into a payment. The browser says WHAT; the server decides HOW MUCH."""
import logging

from fastapi import APIRouter
from pydantic import BaseModel, ConfigDict, Field

from app.errors import InvalidInputError, ServiceUnavailableError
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
    products: ProductStore | None, gateway: PaymentGateway | None, site_url: str
) -> APIRouter:
    router = APIRouter()

    @router.post("/checkout")
    def checkout(body: CheckoutRequest) -> dict[str, str]:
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
        url = gateway.create_checkout(
            lines,
            # Stripe fills in the {CHECKOUT_SESSION_ID} placeholder itself
            success_url=f"{site_url}/checkout/success?session_id={{CHECKOUT_SESSION_ID}}",
            cancel_url=f"{site_url}/cart",
        )
        logger.info("checkout started with %d line(s)", len(lines))
        return {"url": url}

    return router
