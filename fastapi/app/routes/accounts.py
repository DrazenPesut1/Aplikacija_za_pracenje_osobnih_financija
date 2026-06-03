from typing import Annotated
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.database import get_db
from app import models
from app.schemas.account_schemas import FinancialAccountRequest, FinancialAccountResponse, EditFinancialAccountRequest, SavingsAccountRequest, SavingsAccountResponse, SavingsAccountDepositRequest, DebtPaymentRequest, DebtRequest, DebtResponse, TransferRequest
from app.exceptions import not_found, supabaseError
from supabase import create_client
from dotenv import load_dotenv
from fastapi import APIRouter, Header
import uuid
import os

load_dotenv()

supabase = create_client(os.getenv("SUPABASE_URL"), os.getenv("SUPABASE_KEY"))
db_dependency = Annotated[Session, Depends(get_db)]

router = APIRouter(prefix="/accounts", tags=["accounts"])

@router.post("/financial")
def add_financial_account(data: FinancialAccountRequest, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    account = models.FinancialAccount(
        id=str(uuid.uuid4()),
        user_id=user_id,
        name=data.name,
        balance=data.balance,
        icon=data.icon,
        color=data.color,
        account_type=data.account_type,
        last_four_digits=data.last_four_digits,
    )

    db.add(account)
    db.commit()

    return {"message" : "Account created successfully"}

@router.get("/financial", response_model=list[FinancialAccountResponse])
def get_financial_accounts(db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    accounts = db.query(models.FinancialAccount).filter(models.FinancialAccount.user_id == user_id).order_by(models.FinancialAccount.id.asc()).all()

    return accounts

@router.delete("/financial/{account_id}")
def delete_financial_account(account_id: str, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    account = db.query(models.FinancialAccount).filter(models.FinancialAccount.id == account_id, models.FinancialAccount.user_id == user_id).first()

    if not account:
            raise HTTPException(status_code=404, detail="Account not found")
    
    db.delete(account)
    db.commit()

    return {"message" : "Account deleted successfully"}

@router.put("/financial/{account_id}")
def edit_financial_account(account_id: str, data: EditFinancialAccountRequest , db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    account = db.query(models.FinancialAccount).filter(models.FinancialAccount.id == account_id, models.FinancialAccount.user_id == user_id).first()

    if not account:
            raise HTTPException(status_code=404, detail="Account not found")
    
    account.name = data.name
    account.balance = data.balance
    account.icon = data.icon
    account.color = data.color
    account.account_type = data.account_type
    account.last_four_digits = data.last_four_digits
    
    db.commit()

    return {"message" : "Account modified successfully"}

@router.post("/financial/transfer")
def transfer_funds(data: TransferRequest, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    from_account = db.query(models.FinancialAccount).filter(models.FinancialAccount.id == data.from_account_id, models.FinancialAccount.user_id == user_id).first()
    to_account = db.query(models.FinancialAccount).filter(models.FinancialAccount.id == data.to_account_id, models.FinancialAccount.user_id == user_id).first()

    # Replace the custom helper with native None checking
    if from_account is None:
        raise HTTPException(status_code=404, detail="Source account not found or access denied")

    if to_account is None:
        raise HTTPException(status_code=404, detail="Destination account not found or access denied")
    
    if from_account.balance < data.amount:
        raise HTTPException(status_code=400, detail="Insufficient funds to make transfer")

    from_account.balance -= data.amount
    to_account.balance += data.amount

    db.commit()

    return {"message" : "Transfer successful"}


# SAVINGS

@router.post("/savings")
def create_savings_account(data: SavingsAccountRequest, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    if data.initial_amount > 0:
        if not data.account_id:
            raise HTTPException(status_code=400, detail="account_id is required when initial_amount is provided")

        account = db.query(models.FinancialAccount).filter(
            models.FinancialAccount.id == data.account_id,
            models.FinancialAccount.user_id == user_id
        ).first()

        if not account:
            raise not_found(account)

        if account.balance < data.initial_amount:
            raise HTTPException(status_code=400, detail="Insufficient balance")

        account.balance -= data.initial_amount

    savings_account = models.SavingsAccount(
        id=str(uuid.uuid4()),
        user_id=user_id,
        name=data.name,
        goal=data.goal,
        amount_saved=data.initial_amount,
    )

    db.add(savings_account)
    db.commit()

    return {"message": "Savings account created successfully"}


@router.post("/savings/{savings_id}/deposit")
def deposit_to_savings(savings_id: str, data: SavingsAccountDepositRequest, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    savings_account = db.query(models.SavingsAccount).filter(
        models.SavingsAccount.id == savings_id,
        models.SavingsAccount.user_id == user_id
    ).first()

    if not savings_account:
        raise not_found(savings_account)

    account = db.query(models.FinancialAccount).filter(
        models.FinancialAccount.id == data.account_id,
        models.FinancialAccount.user_id == user_id
    ).first()

    if not account:
        raise not_found(account)

    if account.balance < data.amount:
        raise HTTPException(status_code=400, detail="Insufficient balance")

    if savings_account.amount_saved + data.amount > savings_account.goal:
        raise HTTPException(status_code=400, detail="Deposit exceeds savings goal")

    account.balance -= data.amount
    savings_account.amount_saved += data.amount

    db.commit()

    return {"message": "Deposit successful"}

@router.get("/savings", response_model=list[SavingsAccountResponse])
def get_savings_accounts(db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    savings_accounts = db.query(models.SavingsAccount).filter(
        models.SavingsAccount.user_id == user_id
    ).order_by(models.SavingsAccount.created_at.asc()).all()

    return savings_accounts


@router.delete("/savings/{savings_id}")
def delete_savings_account(savings_id: str, account_id: str, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    savings_account = db.query(models.SavingsAccount).filter(
        models.SavingsAccount.id == savings_id,
        models.SavingsAccount.user_id == user_id
    ).first()

    if not savings_account:
        raise not_found(savings_account)

    account = db.query(models.FinancialAccount).filter(
        models.FinancialAccount.id == account_id,
        models.FinancialAccount.user_id == user_id
    ).first()

    if not account:
        raise not_found(account)

    account.balance += savings_account.amount_saved

    db.delete(savings_account)
    db.commit()

    return {"message": "Savings account deleted and balance returned successfully"}

# Debts

@router.post("/debts")
def create_debt(data: DebtRequest, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    if data.initial_paid_off > 0:
        if not data.account_id:
            raise HTTPException(status_code=400, detail="account_id is required when initial_paid_off is provided")

        account = db.query(models.FinancialAccount).filter(
            models.FinancialAccount.id == data.account_id,
            models.FinancialAccount.user_id == user_id
        ).first()

        if not account:
            raise not_found(account)

        if account.balance < data.initial_paid_off:
            raise HTTPException(status_code=400, detail="Insufficient balance")

        account.balance -= data.initial_paid_off

    debt = models.Debt(
        id=str(uuid.uuid4()),
        user_id=user_id,
        name=data.name,
        amount=data.amount,
        paid_off=data.initial_paid_off,
    )

    db.add(debt)
    db.commit()

    return {"message": "Debt created successfully"}


@router.post("/debts/{debt_id}/pay")
def pay_debt(debt_id: str, data: DebtPaymentRequest, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    debt = db.query(models.Debt).filter(
        models.Debt.id == debt_id,
        models.Debt.user_id == user_id
    ).first()

    if not debt:
        raise not_found(debt)

    account = db.query(models.FinancialAccount).filter(
        models.FinancialAccount.id == data.account_id,
        models.FinancialAccount.user_id == user_id
    ).first()

    if not account:
        raise not_found(account)

    if account.balance < data.amount:
        raise HTTPException(status_code=400, detail="Insufficient balance")

    if debt.paid_off + data.amount > debt.amount:
        raise HTTPException(status_code=400, detail="Payment exceeds debt amount")

    account.balance -= data.amount
    debt.paid_off += data.amount

    db.commit()

    return {"message": "Payment successful"}


@router.get("/debts", response_model=list[DebtResponse])
def get_debts(db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    debts = db.query(models.Debt).filter(
        models.Debt.user_id == user_id
    ).order_by(models.Debt.created_at.asc()).all()

    return debts


@router.delete("/debts/{debt_id}")
def delete_debt(debt_id: str, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    debt = db.query(models.Debt).filter(
        models.Debt.id == debt_id,
        models.Debt.user_id == user_id
    ).first()

    if not debt:
        raise not_found(debt)

    db.delete(debt)
    db.commit()

    return {"message": "Debt deleted successfully"}