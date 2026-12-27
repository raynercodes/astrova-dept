"""Who is allowed into admin routes.

This is a placeholder password screen. Real accounts, with hashed passwords and a
limit on guesses, have to replace it before the store goes online.
"""
import hmac
from collections.abc import Callable
from urllib.parse import unquote

from fastapi import Header

from app.config import Settings
from app.errors import ServiceUnavailableError, UnauthorizedError

MIN_ONLINE_PASSWORD = 32  # outside local development, short passwords count as not set up


def admin_guard(settings: Settings) -> Callable[..., None]:
    """Build a FastAPI dependency that checks the password sent with each request."""

    def require_admin(authorization: str = Header(default="")) -> None:
        scheme, _, sent = authorization.partition(" ")
        given = unquote(sent)  # the page encodes it so any character can be typed
        expected = settings.admin_password
        if settings.admin_open:
            if scheme != "Bearer" or not given:
                raise UnauthorizedError("Sign in required.")
            return
        # Fail closed: nothing configured means nobody gets in
        if not expected or (settings.environment != "dev" and len(expected) < MIN_ONLINE_PASSWORD):
            raise ServiceUnavailableError("Admin isn't set up.")
        # compare_digest takes the same time however wrong the guess is
        if scheme != "Bearer" or not hmac.compare_digest(given.encode(), expected.encode()):
            raise UnauthorizedError("Sign in required.")

    return require_admin
