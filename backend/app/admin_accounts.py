"""Admin: see and manage customer accounts.

Passwords are stored as one-way hashes and are never sent to the page. The admin
can't read them, set them or log in as a customer.
"""
import logging
from collections.abc import Callable
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, Response

from app.accounts import MIN_AGE, Account, AccountStore, age_on
from app.errors import InvalidInputError, NotFoundError, ServiceUnavailableError
from app.orders import OrderStore, paid_orders
from app.payments import PaymentGateway
from app.privacy import erase_account
from app.schemas import AdminAccountRequest, AdminAccountUpdate
from app.subscribers import SubscriberStore

logger = logging.getLogger("astrova")


def admin_accounts_router(
    accounts: AccountStore | None, orders: OrderStore | None, subscribers: SubscriberStore | None,
    gateway: PaymentGateway | None, require_admin: Callable[..., None],
) -> APIRouter:
    router = APIRouter(prefix="/admin/accounts", dependencies=[Depends(require_admin)])

    def open_store() -> AccountStore:
        if accounts is None:
            raise ServiceUnavailableError("Accounts aren't open yet.")
        return accounts

    def existing(email: str) -> tuple[AccountStore, Account]:
        store = open_store()
        account = store.find(email.strip().lower())
        if account is None:
            raise NotFoundError("That account no longer exists. Press Refresh.")
        return store, account

    @router.get("")
    def list_accounts(response: Response) -> dict[str, list[dict]]:
        store = open_store()
        response.headers["Cache-Control"] = "no-store"  # personal details: don't cache
        listed = {person.email for person in subscribers.all()} if subscribers else set()
        return {
            "accounts": [
                {
                    "email": account.email,
                    "name": account.name,
                    "birthday": account.birthday,
                    "joined": account.created_at[:10],
                    "on_email_list": account.email in listed,
                }
                for account in store.list_all()
            ]
        }

    @router.post("/orders")
    def account_orders(body: AdminAccountRequest, response: Response) -> dict[str, list[dict]]:
        _, account = existing(body.email)
        response.headers["Cache-Control"] = "no-store"
        return {"orders": paid_orders(orders, gateway, account.email) if orders else []}

    @router.post("/update")
    def update(body: AdminAccountUpdate) -> dict[str, str]:
        store, account = existing(body.email)
        today = datetime.now(timezone.utc).date()
        if body.birthday > today:
            raise InvalidInputError("Check the birthday.")
        if age_on(body.birthday, today) < MIN_AGE:
            raise InvalidInputError(f"That makes them under {MIN_AGE}. Delete the account instead.")
        # False: a fix by the admin doesn't use up the customer's own one change
        store.update_profile(account.email, body.name, body.birthday, False)
        logger.info("admin edited an account")  # never log who
        return {"message": "Saved."}

    @router.post("/signout")
    def sign_out(body: AdminAccountRequest) -> dict[str, str]:
        store, account = existing(body.email)
        store.end_all_sessions(account.email)
        logger.info("admin signed an account out")
        return {"message": "Signed out on every device."}

    @router.post("/delete")
    def delete(body: AdminAccountRequest) -> dict[str, str]:
        store, account = existing(body.email)
        erase_account(store, orders, subscribers, account.email)
        logger.info("admin deleted an account")
        return {"message": "Account deleted."}

    return router
