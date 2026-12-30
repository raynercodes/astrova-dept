"""A logged-in customer's order history.

An order is noted when checkout starts and only shown once Stripe confirms it was
paid. It's tied to the account that was logged in at checkout, never matched by the
email typed on Stripe's page, so nobody can see orders by signing up with someone
else's address.
"""
import json
import logging
import sqlite3
from collections.abc import Callable
from contextlib import closing
from dataclasses import asdict, dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Protocol

from fastapi import APIRouter, Cookie, Response

from app.accounts import AccountStore, session_email
from app.errors import ServiceUnavailableError, UnauthorizedError
from app.payments import OrderLine, PaymentGateway

logger = logging.getLogger("astrova")

MAX_CHECKS = 10  # most unfinished checkouts we ask Stripe about in one visit


@dataclass(frozen=True)
class Order:
    number: str
    session_id: str  # Stripe's id, used to ask whether it was paid. Never sent to the page
    email: str
    created_at: str
    items: tuple[OrderLine, ...]
    total_cents: int
    paid: bool = False


class OrderStore(Protocol):
    def add(self, order: Order) -> None: ...

    def for_email(self, email: str) -> list[Order]:
        """That account's orders, newest first."""
        ...

    def mark_paid(self, session_id: str, total_cents: int) -> None: ...

    def discard(self, session_id: str) -> None: ...

    def delete_for_email(self, email: str) -> None: ...


def new_order(number: str, session_id: str, email: str, lines: list[OrderLine]) -> Order:
    total = sum(line.unit_amount_cents * line.quantity for line in lines)
    return Order(number, session_id, email, datetime.now(timezone.utc).isoformat(), tuple(lines), total)


class SqliteOrderStore:
    """Local development store: shares the accounts database file."""

    def __init__(self, path: Path) -> None:
        self._path = path

    def add(self, order: Order) -> None:
        with closing(self._connect()) as db, db:
            db.execute(
                "INSERT INTO orders VALUES (?, ?, ?, ?, ?, ?, ?)",
                (order.session_id, order.number, order.email, order.created_at,
                 json.dumps([asdict(line) for line in order.items]), order.total_cents, int(order.paid)),
            )

    def for_email(self, email: str) -> list[Order]:
        with closing(self._connect()) as db:
            rows = db.execute(
                "SELECT number, session_id, email, created_at, items, total_cents, paid "
                "FROM orders WHERE email = ? ORDER BY created_at DESC",
                (email,),
            ).fetchall()
        return [
            Order(number, session, owner, created, tuple(OrderLine(**i) for i in json.loads(items)), total, bool(paid))
            for number, session, owner, created, items, total, paid in rows
        ]

    def mark_paid(self, session_id: str, total_cents: int) -> None:
        with closing(self._connect()) as db, db:
            db.execute("UPDATE orders SET paid = 1, total_cents = ? WHERE session_id = ?", (total_cents, session_id))

    def discard(self, session_id: str) -> None:
        with closing(self._connect()) as db, db:
            db.execute("DELETE FROM orders WHERE session_id = ? AND paid = 0", (session_id,))

    def delete_for_email(self, email: str) -> None:
        with closing(self._connect()) as db, db:
            db.execute("DELETE FROM orders WHERE email = ?", (email,))

    def _connect(self) -> sqlite3.Connection:
        db = sqlite3.connect(self._path)
        db.execute(
            "CREATE TABLE IF NOT EXISTS orders (session_id TEXT PRIMARY KEY, number TEXT NOT NULL, "
            "email TEXT NOT NULL, created_at TEXT NOT NULL, items TEXT NOT NULL, "
            "total_cents INTEGER NOT NULL, paid INTEGER NOT NULL DEFAULT 0)"
        )
        return db


def _confirm_payments(store: OrderStore, gateway: PaymentGateway, orders: list[Order]) -> None:
    for order in [o for o in orders if not o.paid][:MAX_CHECKS]:
        try:
            status = gateway.payment_status(order.session_id)
        except ServiceUnavailableError:
            logger.warning("couldn't check payment for %s", order.number)
            continue  # still show the orders already confirmed
        if status.state == "paid":
            store.mark_paid(order.session_id, status.total_cents)
        elif status.state == "expired":
            store.discard(order.session_id)


def paid_orders(store: OrderStore, gateway: PaymentGateway | None, email: str) -> list[dict]:
    """That account's paid orders, checking any unfinished ones with Stripe first."""
    if gateway is not None:
        _confirm_payments(store, gateway, store.for_email(email))
    return [
        {
            "number": order.number,
            "placed_at": order.created_at,
            "total_cents": order.total_cents,
            "items": [asdict(line) for line in order.items],
        }
        for order in store.for_email(email)
        if order.paid
    ]


def order_router(
    store: OrderStore | None, accounts: AccountStore | None, gateway: PaymentGateway | None,
    clock: Callable[[], float],
) -> APIRouter:
    router = APIRouter(prefix="/account")

    @router.get("/orders")
    def my_orders(response: Response, astrova_session: str = Cookie(default="")) -> dict[str, list[dict]]:
        response.headers["Cache-Control"] = "no-store"
        if store is None or accounts is None:
            raise ServiceUnavailableError("Accounts aren't open yet.")
        email = session_email(accounts, astrova_session, clock())
        if email is None:
            raise UnauthorizedError("Log in to see your orders.")
        return {"orders": paid_orders(store, gateway, email)}

    return router
