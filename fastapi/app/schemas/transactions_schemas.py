from typing import Optional
from pydantic import BaseModel
from datetime import datetime

class TransactionRequest(BaseModel):
    amount: float
    description: Optional[str] = None
    date: datetime
    category_id: str
    account_id: str

class TransactionResponse(BaseModel):
    id: str
    amount: float
    description: Optional[str] = None
    date: datetime
    category_id: str
    account_id: str

    model_config = {"from_attributes": True}