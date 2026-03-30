from pydantic import BaseModel, Field

from utils.object_id import PyObjectId


class DemoResponseDto(BaseModel):
    id: PyObjectId = Field(..., alias="id")
    title: str
    description: str | None = None
