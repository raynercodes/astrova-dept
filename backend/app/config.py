"""Configuration: the only module that reads environment variables."""
import os
from dataclasses import dataclass, field


@dataclass(frozen=True)  # frozen: settings can't be changed by accident at runtime
class Settings:
    environment: str
    allowed_origins: tuple[str, ...]
    log_level: str
    subscribers_db: str = ""  # empty = signups are switched off
    admin_password: str = field(default="", repr=False)
    catalog_db: str = ""  # empty = the catalog is switched off
    uploads_dir: str = ""
    stripe_secret_key: str = field(default="", repr=False)  # empty = checkout is off
    site_url: str = "http://localhost:5173"  # where Stripe sends shoppers back to
    admin_open: bool = False  # True = any password is accepted (local development only)


def load_settings() -> Settings:
    """Build settings from the environment, with safe local defaults."""
    origins = os.getenv("ASTROVA_ALLOWED_ORIGINS", "http://localhost:5173")
    environment = os.getenv("ASTROVA_ENV", "dev")
    # A file on disk is only safe for local work: Lambda's disk is temporary
    stripe_key = os.getenv("STRIPE_SECRET_KEY", "")
    # Local work must never be able to charge a real card
    if environment == "dev" and stripe_key and not stripe_key.startswith(("sk_test_", "rk_test_")):
        raise ValueError("Use a Stripe TEST key (sk_test_...) in development.")
    password = os.getenv("ASTROVA_ADMIN_PASSWORD", "")
    default_db = "subscribers.db" if environment == "dev" else ""
    return Settings(
        environment=environment,
        # Comma-separated list -> tuple, ignoring blanks
        allowed_origins=tuple(o.strip() for o in origins.split(",") if o.strip()),
        log_level=os.getenv("ASTROVA_LOG_LEVEL", "INFO").upper(),
        subscribers_db=os.getenv("ASTROVA_SUBSCRIBERS_DB", default_db),
        admin_password=password,
        # Temporary: on your own computer, with no password chosen, any password signs in.
        # Never on AWS, even if ASTROVA_ENV is forgotten there.
        admin_open=environment == "dev" and not password and "AWS_LAMBDA_FUNCTION_NAME" not in os.environ,
        catalog_db=os.getenv("ASTROVA_CATALOG_DB", "catalog.db" if environment == "dev" else ""),
        uploads_dir=os.getenv("ASTROVA_UPLOADS_DIR", "uploads" if environment == "dev" else ""),
        stripe_secret_key=stripe_key,
        site_url=os.getenv("ASTROVA_SITE_URL", "http://localhost:5173").rstrip("/"),
    )
