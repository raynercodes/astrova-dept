import re
from email import message_from_bytes
from pathlib import Path

import boto3
import pytest
from botocore.stub import ANY, Stubber
from fastapi.testclient import TestClient

from app.config import Settings, load_settings
from app.mailer import Email, EmailSendError, SesSender
from app.main import create_app

TOKEN = "t" * 40
AUTH = {"Authorization": f"Bearer {TOKEN}"}
NOTE = {"subject": "New drop", "body": "It's <here>.\n\nSee beyond."}


class FlakySender:
    live = True

    def __init__(self) -> None:
        self.sent: list[Email] = []

    def send(self, email: Email) -> None:
        if email.to.startswith("bad"):
            raise EmailSendError("nope")
        self.sent.append(email)


def settings(tmp_path: Path) -> Settings:
    return Settings("dev", (), "INFO", str(tmp_path / "s.db"), TOKEN, email_provider="outbox",
                    outbox_dir=str(tmp_path / "outbox"), mailing_address="PO Box 1, Atlanta, GA")


def join(client: TestClient, *emails: str) -> None:
    for email in emails:
        assert client.post("/subscribe", json={"email": email}).status_code == 200


def test_only_the_admin_sees_the_list_or_sends(tmp_path: Path) -> None:
    client = TestClient(create_app(settings(tmp_path)))
    assert client.get("/admin/subscribers").status_code == 401
    assert client.post("/admin/newsletter/send", json={**NOTE, "expected_count": 1}).status_code == 401
    assert client.post("/admin/newsletter/test", json={**NOTE, "to": "a@example.com"}).status_code == 401


def test_each_person_gets_their_own_email_and_can_leave(tmp_path: Path) -> None:
    client = TestClient(create_app(settings(tmp_path)))
    join(client, "a@example.com", "b@example.com")
    listed = client.get("/admin/subscribers", headers=AUTH).json()
    assert sorted(listed["emails"]) == ["a@example.com", "b@example.com"] and listed["live"] is False

    done = client.post("/admin/newsletter/send", json={**NOTE, "expected_count": 2}, headers=AUTH)
    assert done.json() == {"sent": 2, "failed": 0, "live": False}
    mails = [message_from_bytes(f.read_bytes()) for f in (tmp_path / "outbox").glob("*.eml")]
    assert sorted(m["To"] for m in mails) == ["a@example.com", "b@example.com"]
    mail = next(m for m in mails if m["To"] == "a@example.com")
    assert mail["From"] == "ASTROVA DEPT. <hello@astrovadept.com>"
    html = mail.get_payload(1).get_payload(decode=True).decode()
    assert "&lt;here&gt;" in html and "PO Box 1" in html
    path = re.search(r"/api(/unsubscribe/[\w-]+)", mail["List-Unsubscribe"]).group(1)
    assert "a@example.com" not in path

    assert "Unsubscribe me" in client.get(path).text
    assert len(client.get("/admin/subscribers", headers=AUTH).json()["emails"]) == 2  # opening isn't leaving
    assert client.post(path).status_code == 200
    assert client.get("/admin/subscribers", headers=AUTH).json()["emails"] == ["b@example.com"]


def test_a_changed_list_stops_the_send_and_one_failure_does_not(tmp_path: Path) -> None:
    sender = FlakySender()
    client = TestClient(create_app(settings(tmp_path), sender=sender))
    join(client, "good@example.com", "bad@example.com")
    stale = client.post("/admin/newsletter/send", json={**NOTE, "expected_count": 1}, headers=AUTH)
    assert stale.status_code == 422 and sender.sent == []
    done = client.post("/admin/newsletter/send", json={**NOTE, "expected_count": 2}, headers=AUTH)
    assert done.json()["sent"] == 1 and done.json()["failed"] == 1


def test_bad_input_is_refused(tmp_path: Path) -> None:
    client = TestClient(create_app(settings(tmp_path)))
    for bad in ({"subject": "a\nBcc: x@y.com", "body": "hi"}, {"subject": "", "body": "hi"}):
        assert client.post("/admin/newsletter/test", json={**bad, "to": "a@example.com"}, headers=AUTH).status_code == 422
    assert client.post("/admin/newsletter/test", json={**NOTE, "to": "nope"}, headers=AUTH).status_code == 422
    client.post("/admin/newsletter/test", json={**NOTE, "to": "me@example.com"}, headers=AUTH)
    assert len(list((tmp_path / "outbox").glob("*.eml"))) == 1


def test_ses_request_matches_what_amazon_accepts() -> None:
    ses = boto3.client("sesv2", region_name="us-east-1", aws_access_key_id="x", aws_secret_access_key="x")
    mail = Email("a@example.com", "Hi", "text", "<p>html</p>", "https://astrovadept.com/api/unsubscribe/abc")
    with Stubber(ses) as stub:  # checks our request against Amazon's published shape, offline
        stub.add_response("send_email", {"MessageId": "1"},
                          {"FromEmailAddress": "hello@astrovadept.com", "Destination": ANY, "Content": ANY})
        SesSender("hello@astrovadept.com", ses).send(mail)
        stub.add_client_error("send_email", "MessageRejected")
        with pytest.raises(EmailSendError):
            SesSender("hello@astrovadept.com", ses).send(mail)


def test_real_sending_needs_a_password_an_address_and_https(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("ASTROVA_EMAIL_PROVIDER", "ses")
    for name, value in [("ASTROVA_ADMIN_PASSWORD", "p" * 20), ("ASTROVA_MAILING_ADDRESS", "PO Box 1"),
                        ("ASTROVA_PUBLIC_API_URL", "https://astrovadept.com/api")]:
        with pytest.raises(ValueError):
            load_settings()
        monkeypatch.setenv(name, value)
    assert load_settings().email_provider == "ses"
