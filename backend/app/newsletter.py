"""The email list: the admin sees it and writes to it; anyone on it can leave."""
import html
import logging
from collections.abc import Callable

from email_validator import EmailNotValidError, validate_email
from fastapi import APIRouter, Depends, Response
from fastapi.responses import HTMLResponse
from pydantic import BaseModel, ConfigDict, Field, field_validator

from app.errors import InvalidInputError, ServiceUnavailableError
from app.mailer import Email, EmailSender, EmailSendError
from app.subscribers import Subscriber, SubscriberStore

logger = logging.getLogger("astrova")


class Message(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True, extra="forbid")

    subject: str = Field(min_length=1, max_length=150)
    body: str = Field(min_length=1, max_length=20_000)

    @field_validator("subject")
    @classmethod
    def one_line(cls, value: str) -> str:
        if "\n" in value or "\r" in value:  # a line break could smuggle in extra headers
            raise ValueError("The subject must be one line.")
        return value


class TestMessage(Message):
    to: str = Field(max_length=254)


class Broadcast(Message):
    # What the admin saw on screen. If the list changed, ask them to look again.
    expected_count: int = Field(ge=1)


class Address(BaseModel):
    email: str = Field(max_length=254)


def build_email(to: str, message: Message, unsubscribe_url: str, mailing_address: str) -> Email:
    """The same words as plain text and as a simple branded page."""
    footer = f"You're getting this because you joined the ASTROVA DEPT. list.\n{mailing_address}"
    text = f"{message.body}\n\n--\n{footer}\nUnsubscribe: {unsubscribe_url}\n"
    paragraphs = "".join(
        f'<p style="margin:0 0 18px">{html.escape(part).replace(chr(10), "<br>")}</p>'
        for part in message.body.replace("\r\n", "\n").split("\n\n") if part.strip()
    )
    page = (
        '<div style="max-width:560px;margin:0 auto;font-family:Helvetica,Arial,sans-serif;color:#0b0b0c">'
        '<div style="background:#000;color:#d9d9dc;text-align:center;padding:22px;letter-spacing:6px">ASTROVA DEPT.</div>'
        f'<div style="padding:28px 20px;font-size:16px;line-height:1.7">{paragraphs}</div>'
        '<div style="border-top:1px solid #e4e4e7;padding:18px 20px;font-size:12px;color:#606066;text-align:center">'
        f'{html.escape(footer).replace(chr(10), "<br>")}<br>'
        f'<a href="{html.escape(unsubscribe_url)}" style="color:#606066">Unsubscribe</a></div></div>'
    )
    return Email(to=to, subject=message.subject, text=text, html=page, unsubscribe_url=unsubscribe_url)


def _page(title: str, content: str) -> HTMLResponse:
    body = (
        '<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
        '<meta name="robots" content="noindex">'
        f"<title>{title}</title>"
        '<body style="font-family:Helvetica,Arial,sans-serif;text-align:center;padding:15vh 24px">'
        f"<h1>{title}</h1>{content}"
    )
    return HTMLResponse(body, headers={"Cache-Control": "no-store", "Referrer-Policy": "no-referrer"})


def newsletter_router(
    store: SubscriberStore | None,
    sender: EmailSender | None,
    require_admin: Callable[..., None],
    public_api_url: str,
    mailing_address: str,
) -> APIRouter:
    router = APIRouter()

    def ready() -> tuple[SubscriberStore, EmailSender]:
        if store is None or sender is None:
            raise ServiceUnavailableError("Email isn't set up on the server yet.")
        return store, sender

    def email_for(person: Subscriber, message: Message) -> Email:
        url = f"{public_api_url}/unsubscribe/{person.token}"
        return build_email(person.email, message, url, mailing_address or "(your mailing address goes here)")

    @router.get("/admin/subscribers", dependencies=[Depends(require_admin)])
    def list_subscribers(response: Response) -> dict[str, object]:
        subscribers, mail = ready()
        response.headers["Cache-Control"] = "no-store"  # private addresses
        return {"emails": [s.email for s in subscribers.all()], "live": mail.live}

    @router.post("/admin/subscribers/remove", status_code=204, dependencies=[Depends(require_admin)])
    def remove_subscriber(body: Address) -> None:
        ready()[0].remove(body.email.lower())

    @router.post("/admin/newsletter/test", dependencies=[Depends(require_admin)])
    def send_test(message: TestMessage) -> dict[str, bool]:
        mail = ready()[1]
        try:
            to = validate_email(message.to, check_deliverability=False).normalized
        except EmailNotValidError as exc:
            raise InvalidInputError("That test address isn't valid.") from exc
        # A test has a dead unsubscribe link, so it can't remove anybody
        mail.send(email_for(Subscriber(email=to, token="test"), message))
        return {"live": mail.live}

    @router.post("/admin/newsletter/send", dependencies=[Depends(require_admin)])
    def send_to_everyone(message: Broadcast) -> dict[str, object]:
        subscribers, mail = ready()
        people = subscribers.all()
        if len(people) != message.expected_count:
            raise InvalidInputError("The list changed. Refresh and check the number before sending.")
        sent = failed = 0
        for person in people:
            try:
                mail.send(email_for(person, message))
                sent += 1
            except EmailSendError as exc:  # one bad address mustn't stop the rest
                failed += 1
                logger.warning("newsletter: one email failed: %s", exc.message)
        logger.info("newsletter sent=%d failed=%d live=%s", sent, failed, mail.live)
        return {"sent": sent, "failed": failed, "live": mail.live}

    # Opening the link only shows a button: mail scanners open links, and must not unsubscribe people
    @router.get("/unsubscribe/{token}")
    def unsubscribe_page(token: str) -> HTMLResponse:
        return _page(
            "Unsubscribe",
            "<p>Stop getting ASTROVA DEPT. emails?</p>"
            '<form method="post"><button style="padding:12px 28px">Unsubscribe me</button></form>',
        )

    @router.post("/unsubscribe/{token}")
    def unsubscribe(token: str) -> HTMLResponse:
        if store is None:
            raise ServiceUnavailableError("Try again later.")
        store.remove_token(token)
        # Same answer for an unknown link, so nobody can test tokens
        return _page("You're unsubscribed", "<p>You won't get any more emails from us.</p>")

    return router
