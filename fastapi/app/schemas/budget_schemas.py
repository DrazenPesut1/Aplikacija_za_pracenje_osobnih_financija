from datetime import datetime
from pydantic import BaseModel

class MonthlyBudgetRequest(BaseModel):
    limit: float
    month: datetime

class MonthlyBudgetResponse(BaseModel):
    limit: float
    total_spent: float
    percentage_used: float
    trigger_alert : bool

    model_config = {"from_attributes": True}

class CategoryMonthlyBudgetRequest(BaseModel):
    category_id: str
    limit: float
    month: datetime