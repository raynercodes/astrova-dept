"""Shapes of the data coming in. Pydantic rejects anything that doesn't fit."""
from datetime import date

from pydantic import field_validator, BaseModel, EmailStr, Field


class SubscribeRequest(BaseModel):
    email: EmailStr
    # Honeypot: hidden on the page, so people leave it empty and simple bots fill it in
    website: str = Field(default="", max_length=200)


# The store's choice, to keep sign up easy. NIST suggests 15+ when a password is the
# only lock, so the limit on guesses in accounts.py matters. No symbol rules.
MIN_PASSWORD = 8
MAX_PASSWORD = 128  # a limit, so huge inputs can't be used to tie up the server


class SignupRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=MIN_PASSWORD, max_length=MAX_PASSWORD)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=1, max_length=MAX_PASSWORD)


class ProfileRequest(BaseModel):
    name: str = Field(min_length=1, max_length=80)
    birthday: date

    @field_validator("name")
    @classmethod
    def tidy_name(cls, value: str) -> str:
        value = " ".join(value.split())
        if not value:
            raise ValueError("Enter your name.")
        return value

    @field_validator("birthday")
    @classmethod
    def believable(cls, value: date) -> date:
        if value.year < 1900:
            raise ValueError("Check your birthday.")
        return value


class DeleteAccountRequest(BaseModel):
    password: str = Field(min_length=1, max_length=MAX_PASSWORD)


class AdminAccountRequest(BaseModel):
    # Sent in the body, never the URL, so addresses don't end up in server logs
    email: str = Field(min_length=3, max_length=254)


class AdminAccountUpdate(ProfileRequest, AdminAccountRequest):
    """The admin fixing a customer's name or birthday."""
