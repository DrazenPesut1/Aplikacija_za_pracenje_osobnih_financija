from typing import Optional
from pydantic import BaseModel
from datetime import datetime

class TransactionRequest(BaseModel):
    amount: float
    description: Optional[str] = None
    date: datetime
    category_id: str
    account_id: str

class UpdateTransactionRequest(BaseModel):
    id: str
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
    category_name: str
    category_type: str
    category_icon: str
    account_name: str
    category_id: str
    account_id: str

    model_config = {"from_attributes": True}

class FinancialSummary(BaseModel):
    total_balance: float
    total_expenses: float
    total_income: float