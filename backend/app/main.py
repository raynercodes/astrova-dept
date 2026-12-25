"""API entry point. `app` runs locally with uvicorn; `handler` runs on AWS Lambda."""
import logging

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from mangum import Mangum

from app.config import Settings, load_settings
from app.errors import AstrovaError

logger = logging.getLogger("astrova")


def create_app(settings: Settings | None = None) -> FastAPI:
    """App factory: tests can pass their own settings."""
    settings = settings or load_settings()
    logger.setLevel(settings.log_level)

    # Interactive docs are handy in dev and unnecessary surface area in prod
    is_prod = settings.environment == "prod"
    app = FastAPI(
        title="ASTROVA API",
        docs_url=None if is_prod else "/docs",
        redoc_url=None,
        openapi_url=None if is_prod else "/openapi.json",
    )

    # CORS: only our own storefront may call this API from a browser
    app.add_middleware(
        CORSMiddleware,
        allow_origins=list(settings.allowed_origins),
        allow_methods=["GET", "POST"],
        allow_headers=["Content-Type", "Authorization"],
    )

    @app.exception_handler(AstrovaError)
    async def handle_astrova_error(request: Request, exc: AstrovaError) -> JSONResponse:
        logger.warning("%s on %s: %s", exc.code, request.url.path, exc.message)
        return JSONResponse(
            status_code=exc.status_code,
            content={"error": {"code": exc.code, "message": exc.message}},
        )

    @app.get("/health")
    def health() -> dict[str, str]:
        return {"status": "ok", "environment": settings.environment}

    return app


app = create_app()
handler = Mangum(app)  # Translates API Gateway events into requests FastAPI understands
