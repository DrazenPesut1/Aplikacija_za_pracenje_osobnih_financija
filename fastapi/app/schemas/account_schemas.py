from datetime import datetime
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

class TransferRequest(BaseModel):
    from_account_id: str
    to_account_id: str
    amount: float

# Savings

class SavingsAccountRequest(BaseModel):
    name: str
    goal: float
    initial_amount: float = 0.0
    account_id: Optional[str] = None


class SavingsAccountDepositRequest(BaseModel):
    account_id: str
    amount: float


class SavingsAccountResponse(BaseModel):
    id: str
    name: str
    amount_saved: float
    goal: float

    model_config = {"from_attributes": True}

#Debts

class DebtRequest(BaseModel):
    name: str
    amount: float
    initial_paid_off: float = 0.0
    account_id: Optional[str] = None


class DebtPaymentRequest(BaseModel):
    account_id: str
    amount: float


class DebtResponse(BaseModel):
    id: str
    name: str
    amount: float
    paid_off: float

    model_config = {"from_attributes": True}