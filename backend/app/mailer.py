"""Sending email. Two senders share one shape, so the rest of the app can't tell them apart.

`OutboxSender` writes .eml files to a folder, for your computer: nothing leaves it.
`SesSender` sends for real through Amazon SES.
"""
import uuid
from dataclasses import dataclass
from email.message import EmailMessage
from pathlib import Path
from typing import Any, Protocol

from app.errors import AstrovaError


class EmailSendError(AstrovaError):
    status_code = 502
    code = "email_failed"


@dataclass(frozen=True)
class Email:
    to: str
    subject: str
    text: str
    html: str
    unsubscribe_url: str

    def headers(self) -> dict[str, str]:
        """Gmail and others use these to show their own Unsubscribe button."""
        return {
            "List-Unsubscribe": f"<{self.unsubscribe_url}>",
            "List-Unsubscribe-Post": "List-Unsubscribe=One-Click",
        }


class EmailSender(Protocol):
    live: bool  # False means nothing really leaves the computer

    def send(self, email: Email) -> None:
        """Send one email, or raise EmailSendError."""
        ...


class OutboxSender:
    live = False

    def __init__(self, folder: Path, sender: str) -> None:
        self._folder = folder
        self._sender = sender

    def send(self, email: Email) -> None:
        message = EmailMessage()
        message["From"] = self._sender
        message["To"] = email.to
        message["Subject"] = email.subject
        for name, value in email.headers().items():
            message[name] = value
        message.set_content(email.text)
        message.add_alternative(email.html, subtype="html")
        try:
            self._folder.mkdir(parents=True, exist_ok=True)
            (self._folder / f"{uuid.uuid4().hex}.eml").write_bytes(bytes(message))
        except OSError as exc:
            raise EmailSendError("Couldn't write the email to the outbox folder.") from exc


class SesSender:
    live = True

    def __init__(self, sender: str, client: Any = None) -> None:
        if client is None:
            import boto3  # only needed when really sending

            client = boto3.client("sesv2")  # region and keys come from your AWS setup
        self._client = client
        self._sender = sender

    def send(self, email: Email) -> None:
        utf8 = lambda data: {"Data": data, "Charset": "UTF-8"}
        try:
            self._client.send_email(
                FromEmailAddress=self._sender,
                Destination={"ToAddresses": [email.to]},  # one per person: nobody sees the others
                Content={
                    "Simple": {
                        "Subject": utf8(email.subject),
                        "Body": {"Text": utf8(email.text), "Html": utf8(email.html)},
                        "Headers": [{"Name": n, "Value": v} for n, v in email.headers().items()],
                    }
                },
            )
        except Exception as exc:  # boto3 raises many types; the caller only needs "it failed"
            # The type only: AWS error messages can include the recipient's address
            raise EmailSendError(f"Amazon SES refused the email ({type(exc).__name__}).") from exc
