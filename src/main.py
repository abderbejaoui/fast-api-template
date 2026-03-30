from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import FastAPI

from config import settings
from database import mongodb
from modules.demo.controllers.demo_controller import router as demo_router
from modules.health.controller import router as health_router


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

    # Register modules
    app.include_router(health_router)
    app.include_router(demo_router, prefix="/api")

    return app


app = create_app()
