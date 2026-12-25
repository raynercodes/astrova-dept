from fastapi.testclient import TestClient

from app.config import Settings, load_settings
from app.errors import NotFoundError
from app.main import create_app


def make_client(environment: str = "dev") -> TestClient:
    settings = Settings(environment, ("http://localhost:5173",), "INFO")
    return TestClient(create_app(settings))


def test_health() -> None:
    response = make_client().get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "environment": "dev"}


def test_cors_allows_only_the_storefront() -> None:
    client = make_client()
    ours = client.get("/health", headers={"Origin": "http://localhost:5173"})
    other = client.get("/health", headers={"Origin": "https://evil.example"})
    assert ours.headers["access-control-allow-origin"] == "http://localhost:5173"
    assert "access-control-allow-origin" not in other.headers


def test_docs_are_hidden_in_prod() -> None:
    assert make_client("prod").get("/docs").status_code == 404
    assert make_client("prod").get("/openapi.json").status_code == 404
    assert make_client("dev").get("/docs").status_code == 200


def test_custom_errors_have_one_shape() -> None:
    app = create_app(Settings("dev", (), "INFO"))

    @app.get("/boom")
    def boom() -> None:
        raise NotFoundError("No such product")

    response = TestClient(app).get("/boom")
    assert response.status_code == 404
    assert response.json() == {"error": {"code": "not_found", "message": "No such product"}}


def test_origins_are_parsed_from_env(monkeypatch) -> None:
    monkeypatch.setenv("ASTROVA_ALLOWED_ORIGINS", "https://a.com, https://b.com,")
    assert load_settings().allowed_origins == ("https://a.com", "https://b.com")
