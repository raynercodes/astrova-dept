"""Shapes of the data coming in. Pydantic rejects anything that doesn't fit."""
from pydantic import BaseModel, EmailStr, Field


class SubscribeRequest(BaseModel):
    email: EmailStr
    # Honeypot: hidden on the page, so people leave it empty and simple bots fill it in
    website: str = Field(default="", max_length=200)


# NIST asks for 15+ characters when a password is the only lock. No symbol rules:
# length matters more, and a short sentence is easy to remember.
MIN_PASSWORD = 15
MAX_PASSWORD = 128  # a limit, so huge inputs can't be used to tie up the server


class SignupRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=MIN_PASSWORD, max_length=MAX_PASSWORD)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=1, max_length=MAX_PASSWORD)
