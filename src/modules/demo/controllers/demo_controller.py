from typing import Annotated

from fastapi import APIRouter, Depends
from motor.motor_asyncio import AsyncIOMotorDatabase

from database import get_db
from modules.demo.dtos.create_demo_dto import CreateDemoDto
from modules.demo.dtos.demo_response_dto import DemoResponseDto
from modules.demo.services.demo_service import DemoService

router = APIRouter(prefix="/demos", tags=["demos"])

DatabaseDep = Annotated[AsyncIOMotorDatabase, Depends(get_db)]


def _get_service(db: DatabaseDep) -> DemoService:
    return DemoService(db)


ServiceDep = Annotated[DemoService, Depends(_get_service)]


@router.post("", response_model=DemoResponseDto, status_code=201)
async def create_demo(dto: CreateDemoDto, service: ServiceDep) -> DemoResponseDto:
    return await service.create(dto)


@router.get("", response_model=list[DemoResponseDto])
async def list_demos(service: ServiceDep) -> list[DemoResponseDto]:
    return await service.find_all()


@router.get("/{demo_id}", response_model=DemoResponseDto)
async def get_demo(demo_id: str, service: ServiceDep) -> DemoResponseDto:
    return await service.find_one(demo_id)


@router.delete("/{demo_id}", status_code=204)
async def delete_demo(demo_id: str, service: ServiceDep) -> None:
    await service.delete(demo_id)
