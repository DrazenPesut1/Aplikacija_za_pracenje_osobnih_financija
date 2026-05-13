from datetime import datetime
from pydantic import BaseModel

class MonthlyBudgetRequest(BaseModel):
    limit: float
    month: datetime

class MonthlyBudgetResponse(BaseModel):
    limit: float
    total_spent: float

    model_config = {"from_attributes": True}

class CategoryMonthlyBudgetRequest(BaseModel):
    category_id: str
    limit: float
    month: datetime