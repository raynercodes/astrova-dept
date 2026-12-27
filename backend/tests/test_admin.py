from datetime import date
from pathlib import Path

from fastapi.testclient import TestClient

from app.config import Settings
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


def test_admin_is_closed_when_the_token_is_missing_or_short(tmp_path: Path) -> None:
    for token in ("", "short"):
        response = make_client(tmp_path, token).get("/admin/metrics", headers=auth(token))
        assert response.status_code == 503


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


def test_token_is_not_printed_with_settings() -> None:
    assert TOKEN not in repr(Settings("dev", (), "INFO", "", TOKEN))
