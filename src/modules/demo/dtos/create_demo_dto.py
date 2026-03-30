from pydantic import BaseModel, Field


class CreateDemoDto(BaseModel):
    title: str = Field(..., min_length=1, max_length=200)
    description: str | None = Field(default=None, max_length=1000)
