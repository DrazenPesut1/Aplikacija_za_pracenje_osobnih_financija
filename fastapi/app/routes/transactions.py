from typing import Annotated
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.database import get_db
from app import models
from app.schemas.transactions_schemas import TransactionRequest, TransactionResponse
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

@router.get("/transactions")
def get_transactions(db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    transactions = db.query(models.Transaction).filter(
        models.Transaction.user_id == user_id
    ).all()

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
        }
        for t in transactions
    ]

@router.delete("/transactions/{transaction_id}")
def delete_transaction(transaction_id: str, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    transaction = db.query(models.Transaction).filter(models.Transaction.id == transaction_id, models.Transaction.user_id == user_id).first()

    if not transaction:
            raise not_found(transaction)
    
    db.delete(transaction)
    db.commit()

    return {"message" : "Transaction deleted successfully"}
