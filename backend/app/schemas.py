"""Shapes of the data coming in. Pydantic rejects anything that doesn't fit."""
from pydantic import BaseModel, EmailStr, Field


class SubscribeRequest(BaseModel):
    email: EmailStr
    # Honeypot: hidden on the page, so people leave it empty and simple bots fill it in
    website: str = Field(default="", max_length=200)
