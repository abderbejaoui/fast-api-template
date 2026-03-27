"""Reusable FastAPI dependencies."""

from functools import lru_cache

from motor.motor_asyncio import AsyncIOMotorDatabase

from app.core.config import Settings
from app.core.database import mongodb


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    """Cached application settings — use as a FastAPI dependency."""
    return Settings()


def get_db() -> AsyncIOMotorDatabase:
    """Return the active MongoDB database instance."""
    assert mongodb.db is not None, "Database not initialised — is the app running?"
    return mongodb.db
