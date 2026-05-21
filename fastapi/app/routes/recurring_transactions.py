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

router = APIRouter(tags=["reccuring_transactions"])

# Recurring transactions

def calculate_next_due_date(start_date: datetime, frequency: str) -> datetime:
    if frequency == "daily":
        return start_date + relativedelta(days=1)
    elif frequency == "weekly":
        return start_date + relativedelta(weeks=1)
    elif frequency == "monthly":
        return start_date + relativedelta(months=1)

@router.post("/transactions/recurring")
def create_recurring_transaction(data: RecurringTransactionRequest, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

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

    recurring_transaction = models.RecurringTransaction(
        id=str(uuid.uuid4()),
        user_id=user_id,
        amount=data.amount,
        description=data.description,
        category_id=data.category_id,
        account_id=data.account_id,
        frequency=data.frequency,
        start_date=data.start_date,
        next_due_date=data.start_date,
        is_active=True,
    )

    db.add(recurring_transaction)
    db.commit()

    return {"message": "Recurring transaction added successfully"}

@router.get("/transactions/recurring", response_model=list[RecurringTransactionResponse])
def get_recurring_transactions(db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    recurring_transactions = db.query(models.RecurringTransaction).filter(
        models.RecurringTransaction.user_id == user_id
    ).all()

    return [
        RecurringTransactionResponse(
            **rt.__dict__,
            category_name=rt.category.name,
            account_name=rt.account.name,
            category_type=rt.category.category_type
        )
        for rt in recurring_transactions
    ]

@router.put("/transactions/recurring/{recurring_transaction_id}/toggle")
def toggle_recurring_transaction(recurring_transaction_id: str, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    recurring_transaction = db.query(models.RecurringTransaction).filter(
        models.RecurringTransaction.id == recurring_transaction_id,
        models.RecurringTransaction.user_id == user_id
    ).first()

    if not recurring_transaction:
        raise not_found(recurring_transaction)

    recurring_transaction.is_active = not recurring_transaction.is_active

    if recurring_transaction.is_active:
        recurring_transaction.next_due_date = datetime.now(timezone.utc)

    db.commit()

    status = "activated" if recurring_transaction.is_active else "deactivated"
    return {"message": f"Recurring transaction {status} successfully"}

@router.post("/transactions/recurring/process")
def process_recurring_transactions(db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    now = datetime.now(timezone.utc)

    due = db.query(models.RecurringTransaction).filter(
        models.RecurringTransaction.user_id == user_id,
        models.RecurringTransaction.is_active == True,
        models.RecurringTransaction.next_due_date <= now
    ).all()

    for rt in due:
        transaction = models.Transaction(
            id=str(uuid.uuid4()),
            user_id=user_id,
            amount=rt.amount,
            description=rt.description,
            category_id=rt.category_id,
            account_id=rt.account_id,
            date=rt.next_due_date,
        )
        db.add(transaction)

        account = db.query(models.FinancialAccount).filter(
            models.FinancialAccount.id == rt.account_id
        ).first()

        if account:
            if rt.category.category_type == "expense":
                account.balance -= rt.amount
            else:
                account.balance += rt.amount

        rt.last_processed = now
        rt.next_due_date = calculate_next_due_date(rt.next_due_date, rt.frequency)

    db.commit()

    return {"processed": len(due)}

@router.delete("/transactions/recurring/{recurring_transaction_id}")
def delete_recurring_transaction(recurring_transaction_id: str, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    recurring_transaction = db.query(models.RecurringTransaction).filter(
        models.RecurringTransaction.id == recurring_transaction_id,
        models.RecurringTransaction.user_id == user_id
    ).first()

    if not recurring_transaction:
        raise not_found(recurring_transaction)

    db.delete(recurring_transaction)
    db.commit()

    return {"message": "Recurring transaction deleted successfully"}