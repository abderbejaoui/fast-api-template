from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import FastAPI

from app.api.router import api_router
from app.core.config import settings
from app.core.database import mongodb


@asynccontextmanager
async def lifespan(_app: FastAPI) -> AsyncIterator[None]:
    await mongodb.connect()
    yield
    await mongodb.disconnect()


def create_app() -> FastAPI:
    app = FastAPI(
        title=settings.APP_NAME,
        version=settings.APP_VERSION,
        debug=settings.DEBUG,
        lifespan=lifespan,
    )
    app.include_router(api_router)
    return app


app = create_app()
