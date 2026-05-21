from typing import Optional, Literal
from pydantic import BaseModel
from datetime import datetime

class RecurringTransactionRequest(BaseModel):
    amount: float
    description: str
    frequency: Literal["daily", "weekly", "monthly"]
    category_id: str
    account_id: str
    start_date: datetime

class RecurringTransactionResponse(BaseModel):
    id: str
    amount: float
    description: str
    frequency: str
    category_id: str
    account_id: str
    category_name: str
    category_type: str
    account_name: str
    start_date: datetime
    next_due_date: datetime
    last_processed: Optional[datetime] = None
    is_active: bool

    model_config = {"from_attributes": True}