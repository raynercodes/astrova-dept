"""Configuration: the only module that reads environment variables."""
import os
from dataclasses import dataclass


@dataclass(frozen=True)  # frozen: settings can't be changed by accident at runtime
class Settings:
    environment: str
    allowed_origins: tuple[str, ...]
    log_level: str


def load_settings() -> Settings:
    """Build settings from the environment, with safe local defaults."""
    origins = os.getenv("ASTROVA_ALLOWED_ORIGINS", "http://localhost:5173")
    return Settings(
        environment=os.getenv("ASTROVA_ENV", "dev"),
        # Comma-separated list -> tuple, ignoring blanks
        allowed_origins=tuple(o.strip() for o in origins.split(",") if o.strip()),
        log_level=os.getenv("ASTROVA_LOG_LEVEL", "INFO").upper(),
    )
