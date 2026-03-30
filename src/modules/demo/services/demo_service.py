from typing import Any

from bson import ObjectId
from fastapi import HTTPException
from motor.motor_asyncio import AsyncIOMotorDatabase

from modules.demo.dtos.create_demo_dto import CreateDemoDto
from modules.demo.dtos.demo_response_dto import DemoResponseDto
from modules.demo.schemas.demo_schema import DEMO_COLLECTION


class DemoService:
    def __init__(self, db: AsyncIOMotorDatabase) -> None:
        self.collection = db[DEMO_COLLECTION]

    async def create(self, dto: CreateDemoDto) -> DemoResponseDto:
        doc = dto.model_dump()
        result = await self.collection.insert_one(doc)
        created = await self.collection.find_one({"_id": result.inserted_id})
        if not created:
            raise HTTPException(status_code=500, detail="Failed to retrieve created document")
        return self._to_response(created)

    async def find_all(self) -> list[DemoResponseDto]:
        cursor = self.collection.find()
        return [self._to_response(doc) async for doc in cursor]

    async def find_one(self, demo_id: str) -> DemoResponseDto:
        doc = await self.collection.find_one({"_id": ObjectId(demo_id)})
        if not doc:
            raise HTTPException(status_code=404, detail=f"Demo {demo_id} not found")
        return self._to_response(doc)

    async def delete(self, demo_id: str) -> None:
        result = await self.collection.delete_one({"_id": ObjectId(demo_id)})
        if result.deleted_count == 0:
            raise HTTPException(status_code=404, detail=f"Demo {demo_id} not found")

    @staticmethod
    def _to_response(doc: dict[str, Any]) -> DemoResponseDto:
        return DemoResponseDto(
            id=str(doc["_id"]),
            title=doc["title"],
            description=doc.get("description"),
        )
