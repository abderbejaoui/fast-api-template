"""Reusable FastAPI dependencies."""

from functools import lru_cache

from app.core.config import Settings


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    """Cached application settings — use as a FastAPI dependency."""
    return Settings()
