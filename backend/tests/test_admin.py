from datetime import date
from pathlib import Path
from urllib.parse import quote

import pytest
from fastapi.testclient import TestClient

from app.config import Settings, load_settings
from app.main import create_app
from app.metrics import build_metrics

TOKEN = "t" * 40


def make_client(tmp_path: Path, token: str = TOKEN) -> TestClient:
    return TestClient(create_app(Settings("dev", (), "INFO", str(tmp_path / "s.db"), token)))


def auth(token: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {token}"}


def test_metrics_need_the_right_token(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    assert client.get("/admin/metrics").status_code == 401
    assert client.get("/admin/metrics", headers=auth("wrong")).status_code == 401


def test_online_admin_is_closed_without_a_long_password(tmp_path: Path) -> None:
    for password in ("", "short"):
        settings = Settings("prod", (), "INFO", str(tmp_path / "s.db"), password)
        response = TestClient(create_app(settings)).get("/admin/metrics", headers=auth(password or "x"))
        assert response.status_code == 503


def test_any_password_works_locally_when_none_is_chosen(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.delenv("ASTROVA_ADMIN_PASSWORD", raising=False)
    monkeypatch.delenv("ASTROVA_ENV", raising=False)
    monkeypatch.setenv("ASTROVA_SUBSCRIBERS_DB", str(tmp_path / "s.db"))
    client = TestClient(create_app(load_settings()))
    assert client.get("/admin/metrics", headers=auth("anything")).status_code == 200
    assert client.get("/admin/metrics").status_code == 401  # still needs something typed


def test_the_open_door_never_opens_online(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.delenv("ASTROVA_ADMIN_PASSWORD", raising=False)
    monkeypatch.setenv("ASTROVA_ENV", "prod")
    assert not load_settings().admin_open
    monkeypatch.delenv("ASTROVA_ENV")
    monkeypatch.setenv("AWS_LAMBDA_FUNCTION_NAME", "astrova-api")
    assert not load_settings().admin_open


def test_a_chosen_password_is_enforced_even_with_symbols(tmp_path: Path) -> None:
    client = make_client(tmp_path, "my pass ✨")
    assert client.get("/admin/metrics", headers=auth(quote("my pass ✨"))).status_code == 200
    assert client.get("/admin/metrics", headers=auth("guess")).status_code == 401


def test_metrics_count_signups_without_exposing_addresses(tmp_path: Path) -> None:
    client = make_client(tmp_path)
    for email in ("a@example.com", "b@example.com"):
        client.post("/subscribe", json={"email": email})
    response = client.get("/admin/metrics", headers=auth(TOKEN))
    assert response.status_code == 200
    assert response.json()["total"] == 2
    assert response.headers["cache-control"] == "no-store"
    assert "example.com" not in response.text


def test_empty_days_are_zero_and_the_week_is_seven_days() -> None:
    metrics = build_metrics({"2026-12-26": 3, "2026-12-20": 1, "2026-12-19": 5}, date(2026, 12, 26))
    assert len(metrics["daily"]) == 14
    assert metrics["last_7_days"] == 4  # Dec 20 to 26; Dec 19 is outside
    assert metrics["total"] == 9


def test_password_is_not_printed_with_settings() -> None:
    assert TOKEN not in repr(Settings("dev", (), "INFO", "", TOKEN))
