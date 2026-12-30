"""Your Privacy Choices: see, correct or delete your information without emailing anyone."""
import logging
from collections.abc import Callable
from datetime import date, datetime, timezone

from fastapi import APIRouter, Cookie, Response
from fastapi.responses import JSONResponse

from app.accounts import (
    COOKIE,
    MAX_ATTEMPTS,
    MIN_AGE,
    Account,
    AccountStore,
    age_on,
    session_email,
    too_young_response,
    verify_password,
)
from app.errors import InvalidInputError, ServiceUnavailableError, TooManyAttemptsError, UnauthorizedError
from app.orders import OrderStore
from app.schemas import DeleteAccountRequest, ProfileRequest
from app.subscribers import SubscriberStore

logger = logging.getLogger("astrova")


def erase_account(
    accounts: AccountStore, orders: OrderStore | None, subscribers: SubscriberStore | None, email: str
) -> None:
    """Remove everything we hold for an address. Used by the customer and by the admin."""
    # Orders first: left behind, they'd show to whoever signed up with this address next
    if orders:
        orders.delete_for_email(email)
    if subscribers:
        subscribers.remove(email)
    accounts.delete(email)


def privacy_router(
    accounts: AccountStore | None, orders: OrderStore | None, subscribers: SubscriberStore | None,
    secure_cookie: bool, clock: Callable[[], float],
) -> APIRouter:
    router = APIRouter(prefix="/account")

    def signed_in(token: str) -> tuple[AccountStore, Account]:
        """Every route here acts only on the account that owns the session, never on a typed address."""
        if accounts is None:
            raise ServiceUnavailableError("Accounts aren't open yet.")
        email = session_email(accounts, token, clock())
        account = accounts.find(email) if email else None
        if account is None:
            raise UnauthorizedError("Log in to continue.")
        return accounts, account

    def details(account: Account) -> dict[str, str | bool | None]:
        return {
            "email": account.email,
            "name": account.name,
            "birthday": account.birthday,
            "can_change_birthday": not account.birthday_corrected,
        }

    @router.get("/data")
    def my_data(response: Response, astrova_session: str = Cookie(default="")) -> dict[str, str | bool | None]:
        response.headers["Cache-Control"] = "no-store"
        return details(signed_in(astrova_session)[1])

    @router.post("/details", response_model=None)
    def correct(
        body: ProfileRequest, astrova_session: str = Cookie(default="")
    ) -> dict[str, str | bool | None] | JSONResponse:
        store, account = signed_in(astrova_session)
        if account.birthday is None:
            raise InvalidInputError("Finish setting up your account first.")
        new_birthday = body.birthday != date.fromisoformat(account.birthday)
        if new_birthday:
            # One correction only, so birthday discounts can't be collected all year
            if account.birthday_corrected:
                raise InvalidInputError("Your birthday has already been changed once.")
            today = datetime.fromtimestamp(clock(), timezone.utc).date()
            if body.birthday > today:
                raise InvalidInputError("Check your birthday.")
            if age_on(body.birthday, today) < MIN_AGE:
                erase_account(store, orders, subscribers, account.email)
                return too_young_response(secure_cookie)
        store.update_profile(account.email, body.name, body.birthday, new_birthday)
        return details(store.find(account.email) or account)

    @router.post("/unsubscribe")
    def stop_emails(astrova_session: str = Cookie(default="")) -> dict[str, str]:
        _, account = signed_in(astrova_session)
        if subscribers:
            subscribers.remove(account.email)
        # Same answer either way: sign-up emails aren't verified, so don't say who was on the list
        return {"message": "You won't get emails from our list."}

    @router.post("/delete")
    def delete_account(
        body: DeleteAccountRequest, response: Response, astrova_session: str = Cookie(default="")
    ) -> dict[str, str]:
        store, account = signed_in(astrova_session)
        # Asks for the password again, so an unattended screen isn't enough to delete
        if store.count_attempt(account.email, clock()) > MAX_ATTEMPTS:
            raise TooManyAttemptsError("Too many tries. Wait 15 minutes, then try again.")
        if not verify_password(body.password, account.password_hash):
            raise InvalidInputError("That password isn't right.")
        erase_account(store, orders, subscribers, account.email)
        logger.info("account deleted by its owner")
        response.delete_cookie(COOKIE, path="/", httponly=True, samesite="lax", secure=secure_cookie)
        return {"message": "Your account has been deleted."}

    return router
