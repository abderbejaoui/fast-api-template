from motor.motor_asyncio import AsyncIOMotorClient, AsyncIOMotorDatabase

from config import settings


class MongoDB:
    """Manages the async MongoDB connection lifecycle."""

    client: AsyncIOMotorClient | None = None
    db: AsyncIOMotorDatabase | None = None

    async def connect(self) -> None:
        self.client = AsyncIOMotorClient(settings.MONGODB_URL)
        self.db = self.client[settings.MONGODB_DB_NAME]

    async def disconnect(self) -> None:
        if self.client:
            self.client.close()


mongodb = MongoDB()


def get_db() -> AsyncIOMotorDatabase:
    """FastAPI dependency — returns the active MongoDB database instance."""
    assert mongodb.db is not None, "Database not initialised — is the app running?"
    return mongodb.db
