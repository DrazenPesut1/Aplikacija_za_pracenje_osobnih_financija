from typing import Optional
from pydantic import BaseModel

#Financial Accounts

class FinancialAccountRequest(BaseModel):
    name: str
    balance: float
    icon: str
    color: str
    account_type: str
    last_four_digits: Optional[str] = None

class FinancialAccountResponse(BaseModel):
    id: str
    name: str
    balance: float
    icon: str
    color: str
    account_type: str
    last_four_digits: Optional[str] = None

    model_config = {"from_attributes": True}

class EditFinancialAccountRequest(BaseModel):
    name: str
    balance: float
    icon: str
    color: str
    account_type: str
    last_four_digits: Optional[str] = None

    model_config = {"from_attributes": True}


# Savings