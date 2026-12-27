"""Who is allowed into admin routes."""
import hmac
from collections.abc import Callable

from fastapi import Header

from app.errors import ServiceUnavailableError, UnauthorizedError

MIN_TOKEN_LENGTH = 32  # short tokens can be guessed, so they count as not set up


def admin_guard(expected: str) -> Callable[..., None]:
    """Build a FastAPI dependency that only lets the right bearer token through."""

    def require_admin(authorization: str = Header(default="")) -> None:
        # Fail closed: no token configured means nobody gets in
        if len(expected) < MIN_TOKEN_LENGTH:
            raise ServiceUnavailableError("Admin isn't set up.")
        scheme, _, given = authorization.partition(" ")
        # compare_digest takes the same time however wrong the guess is
        if scheme != "Bearer" or not hmac.compare_digest(given.encode(), expected.encode()):
            raise UnauthorizedError("Sign in required.")

    return require_admin
