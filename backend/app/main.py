"""API entry point. `app` runs locally with uvicorn; `handler` runs on AWS Lambda."""
import logging
import time
from datetime import datetime, timezone
from pathlib import Path

from fastapi import Depends, FastAPI, Request, Response
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from mangum import Mangum

from app.accounts import AccountStore, SqliteAccountStore, account_router
from app.admin_accounts import admin_accounts_router
from app.catalog import catalog_router
from app.checkout import checkout_router
from app.config import Settings, load_settings
from app.errors import AstrovaError, ServiceUnavailableError
from app.hero import HeroStore, SqliteHeroStore, hero_router
from app.images import ImageStore, LocalImageStore
from app.mailer import EmailSender, OutboxSender, SesSender
from app.metrics import Metrics, build_metrics
from app.newsletter import newsletter_router
from app.orders import OrderStore, SqliteOrderStore, order_router
from app.privacy import privacy_router
from app.payments import PaymentGateway, StripeGateway
from app.products import ProductStore, SqliteProductStore
from app.schemas import SubscribeRequest
from app.security import admin_guard
from app.subscribers import SqliteSubscriberStore, SubscriberStore

logger = logging.getLogger("astrova")


def create_app(
    settings: Settings | None = None,
    store: SubscriberStore | None = None,
    products: ProductStore | None = None,
    images: ImageStore | None = None,
    gateway: PaymentGateway | None = None,
    sender: EmailSender | None = None,
    hero: HeroStore | None = None,
    accounts: AccountStore | None = None,
    orders: OrderStore | None = None,
) -> FastAPI:
    """App factory: tests can pass their own settings and stores."""
    settings = settings or load_settings()
    logger.setLevel(settings.log_level)
    if store is None and settings.subscribers_db:
        store = SqliteSubscriberStore(Path(settings.subscribers_db))

    if products is None and settings.catalog_db:
        products = SqliteProductStore(Path(settings.catalog_db))
    if images is None and settings.uploads_dir:
        images = LocalImageStore(Path(settings.uploads_dir))

    if gateway is None and settings.stripe_secret_key:
        gateway = StripeGateway(settings.stripe_secret_key)

    if hero is None and settings.catalog_db:
        hero = SqliteHeroStore(Path(settings.catalog_db))
    if sender is None and settings.email_provider == "ses":
        sender = SesSender(settings.email_from)
    if sender is None and settings.email_provider == "outbox":
        sender = OutboxSender(Path(settings.outbox_dir), settings.email_from)

    if accounts is None and settings.accounts_db:
        accounts = SqliteAccountStore(Path(settings.accounts_db))
    if orders is None and settings.accounts_db:
        orders = SqliteOrderStore(Path(settings.accounts_db))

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
        allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE"],
        allow_headers=["Content-Type", "Authorization"],
    )

    @app.exception_handler(AstrovaError)
    async def handle_astrova_error(request: Request, exc: AstrovaError) -> JSONResponse:
        logger.warning("%s on %s: %s", exc.code, request.url.path, exc.message)
        return JSONResponse(
            status_code=exc.status_code,
            content={"error": {"code": exc.code, "message": exc.message}},
        )

    @app.exception_handler(RequestValidationError)
    async def handle_invalid_request(request: Request, exc: RequestValidationError) -> JSONResponse:
        # Same shape as our own errors, without echoing the input back
        return JSONResponse(
            status_code=422,
            content={"error": {"code": "invalid_request", "message": "Check what you entered."}},
        )

    @app.post("/subscribe")
    def subscribe(body: SubscribeRequest) -> dict[str, str]:
        reply = {"message": "You're on the list."}
        if body.website:  # a bot: answer normally, save nothing
            return reply
        if store is None:
            raise ServiceUnavailableError("Signups aren't open yet.")
        if store.add(body.email.lower()):
            logger.info("new subscriber")  # never log the address itself
        # Same answer for a repeat signup, so nobody can test who is on the list
        return reply

    @app.get("/admin/metrics", dependencies=[Depends(admin_guard(settings))])
    def admin_metrics(response: Response) -> Metrics:
        if store is None:
            raise ServiceUnavailableError("There is no signup database yet.")
        response.headers["Cache-Control"] = "no-store"  # private numbers: don't cache
        return build_metrics(store.counts_by_day(), datetime.now(timezone.utc).date())

    app.include_router(catalog_router(products, images, admin_guard(settings)))

    app.include_router(hero_router(hero, products, images, admin_guard(settings)))

    app.include_router(
        newsletter_router(store, sender, admin_guard(settings), settings.public_api_url, settings.mailing_address)
    )

    app.include_router(admin_accounts_router(accounts, orders, store, gateway, admin_guard(settings)))

    app.include_router(checkout_router(products, gateway, settings.site_url, accounts, orders))

    # Secure cookies need https, which local development doesn't have
    app.include_router(account_router(accounts, secure_cookie=settings.environment != "dev"))
    app.include_router(order_router(orders, accounts, gateway, time.time))
    app.include_router(
        privacy_router(accounts, orders, store, secure_cookie=settings.environment != "dev", clock=time.time)
    )

    @app.get("/health")
    def health() -> dict[str, str]:
        return {"status": "ok", "environment": settings.environment}

    return app


app = create_app()
handler = Mangum(app)  # Translates API Gateway events into requests FastAPI understands
