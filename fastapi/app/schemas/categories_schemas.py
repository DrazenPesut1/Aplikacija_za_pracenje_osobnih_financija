from typing import Optional
from pydantic import BaseModel

class CategoryRequest(BaseModel):
    name: str
    icon: str
    budget: float
    category_type: str

class CategoryResponse(BaseModel):
    id: str
    name: str
    icon: str
    budget: float
    category_type: str

    model_config = {"from_attributes": True}