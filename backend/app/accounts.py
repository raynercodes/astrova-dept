"""Customer accounts: sign up, log in, log out.

The rules that keep this safe:
- Passwords are never stored. Each is run through scrypt with its own random salt.
- A session is a random token in a cookie that page scripts can't read. Only the
  token's SHA-256 is saved, so a copied database can't be used to log in as anyone.
- Too many tries on one address are refused for a while.

Routes only know the `AccountStore` shape, so moving from SQLite to DynamoDB later
means writing one new class.
"""
import hashlib
import hmac
import logging
import secrets
import sqlite3
import time
from collections.abc import Callable
from contextlib import closing
from dataclasses import dataclass
from datetime import date, datetime, timezone
from pathlib import Path
from typing import Protocol

from fastapi import APIRouter, Cookie, Response
from fastapi.responses import JSONResponse

from app.errors import (
    AccountExistsError,
    InvalidInputError,
    ServiceUnavailableError,
    TooManyAttemptsError,
    TooYoungError,
    UnauthorizedError,
)
from app.schemas import LoginRequest, ProfileRequest, SignupRequest

logger = logging.getLogger("astrova")

COOKIE = "astrova_session"
SESSION_SECONDS = 30 * 24 * 60 * 60
MAX_ATTEMPTS = 5
ATTEMPT_WINDOW_SECONDS = 15 * 60

MIN_AGE = 13  # US children's privacy law (COPPA): we don't keep details of anyone younger
AGE_COOKIE = "astrova_age"  # stops someone going back and typing a different birthday
AGE_COOKIE_SECONDS = 24 * 60 * 60
TOO_YOUNG = "Sorry, we can't create an account for you."

# One of the scrypt settings OWASP recommends (16 MiB of memory per guess)
SCRYPT_N, SCRYPT_R, SCRYPT_P = 2**14, 8, 5


def _scrypt(password: str, salt: bytes, n: int, r: int, p: int) -> bytes:
    return hashlib.scrypt(password.encode(), salt=salt, n=n, r=r, p=p, dklen=32)


def hash_password(password: str) -> str:
    """Returns "scrypt$n$r$p$salt$hash": the settings travel with the hash, so they can be raised later."""
    salt = secrets.token_bytes(16)
    digest = _scrypt(password, salt, SCRYPT_N, SCRYPT_R, SCRYPT_P)
    return f"scrypt${SCRYPT_N}${SCRYPT_R}${SCRYPT_P}${salt.hex()}${digest.hex()}"


def verify_password(password: str, stored: str) -> bool:
    _, n, r, p, salt, digest = stored.split("$")
    given = _scrypt(password, bytes.fromhex(salt), int(n), int(r), int(p))
    return hmac.compare_digest(given, bytes.fromhex(digest))  # same time however wrong it is


def age_on(birthday: date, today: date) -> int:
    had_birthday = (today.month, today.day) >= (birthday.month, birthday.day)
    return today.year - birthday.year - (0 if had_birthday else 1)


def _token_hash(token: str) -> str:
    return hashlib.sha256(token.encode()).hexdigest()


@dataclass(frozen=True)
class Account:
    email: str
    password_hash: str
    name: str | None = None  # None until the "about you" step is done
    birthday: str | None = None  # "YYYY-MM-DD"
    birthday_corrected: bool = False
    created_at: str = ""  # UTC, filled in by the database


class AccountStore(Protocol):
    def create(self, email: str, password_hash: str) -> bool:
        """Save a new account. Returns False if the address already has one."""
        ...

    def find(self, email: str) -> Account | None: ...

    def set_profile(self, email: str, name: str, birthday: date) -> None: ...

    def update_profile(self, email: str, name: str, birthday: date, birthday_changed: bool) -> None: ...

    def list_all(self) -> list[Account]:
        """Every account, newest first. For the admin only."""
        ...

    def end_all_sessions(self, email: str) -> None: ...

    def delete(self, email: str) -> None:
        """Remove the account and everything saved for signing in to it."""
        ...

    def add_session(self, token_hash: str, email: str, expires_at: float) -> None: ...

    def session_email(self, token_hash: str, now: float) -> str | None:
        """Who a session belongs to, or None if it's unknown or expired."""
        ...

    def end_session(self, token_hash: str) -> None: ...

    def count_attempt(self, email: str, now: float) -> int:
        """Record a try and return how many there have been in the current window."""
        ...

    def clear_attempts(self, email: str) -> None: ...


_COLUMNS = "email, password_hash, name, birthday, birthday_corrected, created_at"  # fixed text, never user input


def _account(row: tuple) -> Account:
    email, password_hash, name, birthday, corrected, created_at = row
    return Account(email, password_hash, name, birthday, bool(corrected), created_at)


class SqliteAccountStore:
    """Local development store: one file, nothing to install."""

    def __init__(self, path: Path) -> None:
        self._path = path

    def create(self, email: str, password_hash: str) -> bool:
        with closing(self._connect()) as db, db:
            cursor = db.execute(
                "INSERT OR IGNORE INTO accounts (email, password_hash) VALUES (?, ?)", (email, password_hash)
            )
            return cursor.rowcount == 1

    def find(self, email: str) -> Account | None:
        with closing(self._connect()) as db:
            row = db.execute(
                f"SELECT {_COLUMNS} FROM accounts WHERE email = ?", (email,)
            ).fetchone()
            return _account(row) if row else None

    def list_all(self) -> list[Account]:
        with closing(self._connect()) as db:
            rows = db.execute(f"SELECT {_COLUMNS} FROM accounts ORDER BY created_at DESC, email").fetchall()
        return [_account(row) for row in rows]

    def end_all_sessions(self, email: str) -> None:
        with closing(self._connect()) as db, db:
            db.execute("DELETE FROM sessions WHERE email = ?", (email,))

    def set_profile(self, email: str, name: str, birthday: date) -> None:
        with closing(self._connect()) as db, db:
            db.execute(
                "UPDATE accounts SET name = ?, birthday = ? WHERE email = ?", (name, birthday.isoformat(), email)
            )

    def update_profile(self, email: str, name: str, birthday: date, birthday_changed: bool) -> None:
        with closing(self._connect()) as db, db:
            db.execute(
                "UPDATE accounts SET name = ?, birthday = ?, birthday_corrected = MAX(COALESCE(birthday_corrected, 0), ?) "
                "WHERE email = ?",
                (name, birthday.isoformat(), int(birthday_changed), email),
            )

    def delete(self, email: str) -> None:
        with closing(self._connect()) as db, db:
            for table in ("sessions", "attempts", "accounts"):
                db.execute(f"DELETE FROM {table} WHERE email = ?", (email,))

    def add_session(self, token_hash: str, email: str, expires_at: float) -> None:
        with closing(self._connect()) as db, db:
            db.execute("DELETE FROM sessions WHERE expires_at <= ?", (time.time(),))  # tidy up old ones
            db.execute("INSERT INTO sessions VALUES (?, ?, ?)", (token_hash, email, expires_at))

    def session_email(self, token_hash: str, now: float) -> str | None:
        with closing(self._connect()) as db:
            row = db.execute(
                "SELECT email FROM sessions WHERE token_hash = ? AND expires_at > ?", (token_hash, now)
            ).fetchone()
            return row[0] if row else None

    def end_session(self, token_hash: str) -> None:
        with closing(self._connect()) as db, db:
            db.execute("DELETE FROM sessions WHERE token_hash = ?", (token_hash,))

    def count_attempt(self, email: str, now: float) -> int:
        with closing(self._connect()) as db, db:
            db.execute("DELETE FROM attempts WHERE at <= ?", (now - ATTEMPT_WINDOW_SECONDS,))
            db.execute("INSERT INTO attempts VALUES (?, ?)", (email, now))
            return db.execute("SELECT COUNT(*) FROM attempts WHERE email = ?", (email,)).fetchone()[0]

    def clear_attempts(self, email: str) -> None:
        with closing(self._connect()) as db, db:
            db.execute("DELETE FROM attempts WHERE email = ?", (email,))

    def _connect(self) -> sqlite3.Connection:
        db = sqlite3.connect(self._path)
        db.execute(
            "CREATE TABLE IF NOT EXISTS accounts (email TEXT PRIMARY KEY, password_hash TEXT NOT NULL, "
            "created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)"
        )
        db.execute(
            "CREATE TABLE IF NOT EXISTS sessions (token_hash TEXT PRIMARY KEY, email TEXT NOT NULL, "
            "expires_at REAL NOT NULL)"
        )
        db.execute("CREATE TABLE IF NOT EXISTS attempts (email TEXT NOT NULL, at REAL NOT NULL)")
        # Databases made before name and birthday existed get the two columns added
        have = {row[1] for row in db.execute("PRAGMA table_info(accounts)")}
        for column, kind in (("name", "TEXT"), ("birthday", "TEXT"), ("birthday_corrected", "INTEGER")):
            if column not in have:
                db.execute(f"ALTER TABLE accounts ADD COLUMN {column} {kind}")
        return db


def session_email(store: AccountStore, token: str, now: float) -> str | None:
    """Who the session cookie belongs to, or None."""
    return store.session_email(_token_hash(token), now) if token else None


def too_young_response(secure_cookie: bool) -> JSONResponse:
    """Refuse, log them out and remember for a day. Built by hand, not raised, so the cookies go too."""
    logger.info("account removed: under the minimum age")
    refusal = JSONResponse({"error": {"code": TooYoungError.code, "message": TOO_YOUNG}}, 403)
    refusal.delete_cookie(COOKIE, path="/", httponly=True, samesite="lax", secure=secure_cookie)
    refusal.set_cookie(
        AGE_COOKIE, "1", max_age=AGE_COOKIE_SECONDS, httponly=True, samesite="lax", secure=secure_cookie
    )
    return refusal


def account_router(store: AccountStore | None, secure_cookie: bool, clock: Callable[[], float] = time.time) -> APIRouter:
    router = APIRouter(prefix="/account")
    # Checked when an address has no account, so both cases take the same time
    decoy_hash = hash_password(secrets.token_urlsafe(16))

    def require_store() -> AccountStore:
        if store is None:
            raise ServiceUnavailableError("Accounts aren't open yet.")
        return store

    def limit(accounts: AccountStore, email: str) -> None:
        if accounts.count_attempt(email, clock()) > MAX_ATTEMPTS:
            raise TooManyAttemptsError("Too many tries. Wait 15 minutes, then try again.")

    def who(accounts: AccountStore, email: str | None) -> dict[str, str | None]:
        account = accounts.find(email) if email else None
        # The birthday is never sent back: the page has no use for it
        return {"email": email, "name": account.name if account else None}

    def start_session(accounts: AccountStore, email: str, response: Response) -> dict[str, str | None]:
        accounts.clear_attempts(email)
        token = secrets.token_urlsafe(32)
        accounts.add_session(_token_hash(token), email, clock() + SESSION_SECONDS)
        response.set_cookie(
            COOKIE, token, max_age=SESSION_SECONDS, httponly=True, samesite="lax", secure=secure_cookie, path="/"
        )
        return who(accounts, email)

    @router.post("/signup", status_code=201)
    def signup(body: SignupRequest, response: Response, astrova_age: str = Cookie(default="")) -> dict[str, str | None]:
        accounts = require_store()
        if astrova_age:
            raise TooYoungError(TOO_YOUNG)
        email = body.email.lower()
        limit(accounts, email)
        if not accounts.create(email, hash_password(body.password)):
            raise AccountExistsError("We couldn't create that account. If you already have one, log in instead.")
        logger.info("new account")  # never log the address or the password
        return start_session(accounts, email, response)

    @router.post("/login")
    def login(body: LoginRequest, response: Response) -> dict[str, str | None]:
        accounts = require_store()
        email = body.email.lower()
        limit(accounts, email)
        account = accounts.find(email)
        matches = verify_password(body.password, account.password_hash if account else decoy_hash)
        if account is None or not matches:
            # One message for both, so nobody can learn who has an account here
            raise UnauthorizedError("That email or password isn't right.")
        return start_session(accounts, email, response)

    @router.post("/logout")
    def logout(response: Response, astrova_session: str = Cookie(default="")) -> dict[str, str]:
        if store is not None and astrova_session:
            store.end_session(_token_hash(astrova_session))  # the old cookie stops working everywhere
        response.delete_cookie(COOKIE, path="/", httponly=True, samesite="lax", secure=secure_cookie)
        return {"message": "Logged out."}

    @router.get("/me")
    def me(response: Response, astrova_session: str = Cookie(default="")) -> dict[str, str | None]:
        response.headers["Cache-Control"] = "no-store"
        accounts = require_store()
        return who(accounts, session_email(accounts, astrova_session, clock()))

    @router.post("/profile", response_model=None)
    def profile(
        body: ProfileRequest, response: Response, astrova_session: str = Cookie(default="")
    ) -> dict[str, str | None] | JSONResponse:
        accounts = require_store()
        email = session_email(accounts, astrova_session, clock())
        account = accounts.find(email) if email else None
        if email is None or account is None:
            raise UnauthorizedError("Log in to continue.")
        if account.name:
            raise InvalidInputError("Your details are already saved. Change them in Your Privacy Choices.")
        today = datetime.fromtimestamp(clock(), timezone.utc).date()
        if body.birthday > today:
            raise InvalidInputError("Check your birthday.")
        if age_on(body.birthday, today) < MIN_AGE:
            accounts.delete(email)  # keep nothing about them
            return too_young_response(secure_cookie)
        accounts.set_profile(email, body.name, body.birthday)
        return who(accounts, email)

    return router
