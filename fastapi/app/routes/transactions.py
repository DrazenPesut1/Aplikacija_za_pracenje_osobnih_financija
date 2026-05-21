from datetime import datetime, time, timezone
from dateutil.relativedelta import relativedelta
from typing import Annotated, Optional
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import func
from sqlalchemy.orm import Session
from app.database import get_db
from app import models
from app.schemas.transactions_schemas import TransactionRequest, TransactionResponse, FinancialSummary
from app.schemas.recurring_transactions import RecurringTransactionRequest, RecurringTransactionResponse
from app.exceptions import supabaseError, not_found
from supabase import create_client
from dotenv import load_dotenv
from fastapi import APIRouter, Header
import uuid
import os

load_dotenv()

supabase = create_client(os.getenv("SUPABASE_URL"), os.getenv("SUPABASE_KEY"))
db_dependency = Annotated[Session, Depends(get_db)]

router = APIRouter(tags=["transactions"])

@router.post("/transactions")
def add_transaction(data: TransactionRequest, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    transaction = models.Transaction(
        id = str(uuid.uuid4()),
        user_id = user_id,
        amount = data.amount,
        description = data.description,
        date = data.date,
        category_id = data.category_id,
        account_id = data.account_id,
    )

    account = db.query(models.FinancialAccount).filter(
        models.FinancialAccount.id == data.account_id,
        models.FinancialAccount.user_id == user_id
    ).first()

    category = db.query(models.Category).filter(
        models.Category.id == data.category_id,
        models.Category.user_id == user_id
    ).first()

    if not account:
        raise not_found(account)
    if not category:
        raise not_found(category)

    if category.category_type == "expense":
        account.balance -= data.amount
    else:
        account.balance += data.amount

    db.add(transaction)
    db.commit()

    return {"message" : "Transaction added successfully"}


@router.get("/transactions/categories", response_model=list[TransactionResponse])
def get_transactions(start_date: str, end_date: str, db: db_dependency, authorization: Annotated[str, Header()], category_id: Optional[str] = None):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    query = db.query(models.Transaction).filter(models.Transaction.user_id == user_id)

    if category_id:
        query = query.filter(models.Transaction.category_id == category_id)

    if start_date:
        start_dt = datetime.combine(datetime.fromisoformat(start_date), time.min)
        query = query.filter(models.Transaction.date >= start_dt)
        
    if end_date:
        end_dt = datetime.combine(datetime.fromisoformat(end_date), time.max)
        query = query.filter(models.Transaction.date <= end_dt)

    transactions = query.order_by(models.Transaction.date.desc()).all()

    return [
        {
            "id": t.id,
            "amount": t.amount,
            "description": t.description,
            "date": t.date,
            "category_name": t.category.name,
            "category_type": t.category.category_type,
            "category_icon": t.category.icon,
            "account_name": t.account.name,
            "category_id" : t.category_id,
            "account_id" : t.account_id
        }
        for t in transactions
    ]

@router.get("/transactions/accounts", response_model=list[TransactionResponse])
def get_transactions(db: db_dependency, authorization: Annotated[str, Header()], account_id: Optional[str] = None):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    query = db.query(models.Transaction).filter(models.Transaction.user_id == user_id)
    query = query.filter(models.Transaction.account_id == account_id)

    transactions = query.order_by(models.Transaction.date.desc()).all()

    return [
        {
            "id": t.id,
            "amount": t.amount,
            "description": t.description,
            "date": t.date,
            "category_name": t.category.name,
            "category_type": t.category.category_type,
            "category_icon": t.category.icon,
            "account_name": t.account.name,
            "category_id" : t.category_id,
            "account_id" : t.account_id
        }
        for t in transactions
    ]

@router.get("/transactions/summary", response_model=FinancialSummary)
def get_summary(db: db_dependency, authorization: Annotated[str, Header()],start_date: str,end_date: str):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    query = db.query(models.Transaction).filter(
        models.Transaction.user_id == user_id
    )

    if start_date:
        query = query.filter(func.date(models.Transaction.date) >= start_date)
    if end_date:
        query = query.filter(func.date(models.Transaction.date) <= end_date)

    transactions = query.all()

    total_income = sum(t.amount for t in transactions if t.category.category_type == "income")
    total_expenses = sum(t.amount for t in transactions if t.category.category_type == "expense")

    accounts = db.query(models.FinancialAccount).filter(
        models.FinancialAccount.user_id == user_id
    ).all()
    total_balance = sum(a.balance for a in accounts)

    return {
        "total_balance": total_balance,   
        "total_income": total_income,      
        "total_expenses": total_expenses,
    }

@router.delete("/transactions/{transaction_id}")
def delete_transaction(transaction_id: str, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    transaction = db.query(models.Transaction).filter(
        models.Transaction.id == transaction_id, 
        models.Transaction.user_id == user_id
    ).first()

    if not transaction:
        raise HTTPException(status_code=404, detail="Transaction not found")

    account = db.query(models.FinancialAccount).filter(
        models.FinancialAccount.id == transaction.account_id
    ).first()

    if account:
        if transaction.category.category_type == "expense":
            account.balance += transaction.amount
        else:
            account.balance -= transaction.amount

    db.delete(transaction)
    db.commit()

    return {"message": "Transaction deleted successfully"}





    