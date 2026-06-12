from datetime import datetime, time, timedelta
from typing import Annotated
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import func
from sqlalchemy.orm import Session
from app.database import get_db
from app import models
from app.schemas.account_schemas import FinancialAccountRequest, FinancialAccountResponse, EditFinancialAccountRequest, SavingsAccountRequest, SavingsAccountResponse, SavingsAccountDepositRequest, DebtPaymentRequest, DebtRequest, DebtResponse
from app.exceptions import not_found, supabaseError
from supabase import create_client
from dotenv import load_dotenv
from fastapi import APIRouter, Header
import uuid
import os

load_dotenv()

supabase = create_client(os.getenv("SUPABASE_URL"), os.getenv("SUPABASE_KEY"))
db_dependency = Annotated[Session, Depends(get_db)]

router = APIRouter(tags=["analytics"])

@router.get("/analytics/net-flow")
def get_net_flow(start_date: str, end_date: str, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    start_dt = datetime.combine(datetime.fromisoformat(start_date), time.min)
    end_dt = datetime.combine(datetime.fromisoformat(end_date), time.max)

    transactions = db.query(models.Transaction).join(models.Category).filter(
        models.Transaction.user_id == user_id,
        models.Transaction.date >= start_dt,
        models.Transaction.date <= end_dt,
    ).all()

    is_yearly = (end_dt - start_dt).days > 60

    if is_yearly:
        flow = {}
        current = datetime.fromisoformat(start_date).replace(day=1)
        end = datetime.fromisoformat(end_date)
        while current <= end:
            key = current.strftime("%Y-%m")
            flow[key] = 0.0
            next_month = current.month + 1 if current.month < 12 else 1
            next_year = current.year if current.month < 12 else current.year + 1
            current = current.replace(year=next_year, month=next_month)

        for tx in transactions:
            key = tx.date.strftime("%Y-%m")
            if key in flow:
                flow[key] += tx.amount if tx.category.category_type == "income" else -tx.amount
    else:
        flow = {}
        current = datetime.fromisoformat(start_date).date()
        end = datetime.fromisoformat(end_date).date()
        while current <= end:
            flow[str(current)] = 0.0
            current += timedelta(days=1)

        for tx in transactions:
            key = str(tx.date.date())
            if key in flow:
                flow[key] += tx.amount if tx.category.category_type == "income" else -tx.amount

    return [{"date": date, "net": net} for date, net in sorted(flow.items())]

@router.get("/analytics/categories")
def get_category_breakdown(start_date: str, end_date: str, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    start_dt = datetime.combine(datetime.fromisoformat(start_date), time.min)
    end_dt = datetime.combine(datetime.fromisoformat(end_date), time.max)

    transactions = db.query(models.Transaction).join(models.Category).filter(
        models.Transaction.user_id == user_id,
        models.Transaction.date >= start_dt,
        models.Transaction.date <= end_dt,
        models.Category.category_type == "expense",
    ).all()

    breakdown = {}
    for tx in transactions:
        name = tx.category.name
        if name not in breakdown:
            breakdown[name] = 0.0
        breakdown[name] += tx.amount

    return [{"category": ct, "total": total} for ct, total in sorted(breakdown.items(), key=lambda x: x[1], reverse=True)]

@router.get("/analytics/budgets")
def get_budget_breakdown(start_date: str, end_date: str, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    start_dt = datetime.combine(datetime.fromisoformat(start_date), time.min)
    end_dt = datetime.combine(datetime.fromisoformat(end_date), time.max)

    categories = db.query(models.Category).filter(
        models.Category.user_id == user_id,
        models.Category.category_type == "expense",
    ).all()

    result = []
    for category in categories:
        spent = db.query(func.sum(models.Transaction.amount)).filter(
            models.Transaction.user_id == user_id,
            models.Transaction.category_id == category.id,
            models.Transaction.date >= start_dt,
            models.Transaction.date <= end_dt,
        ).scalar() or 0.0

        result.append({
            "category": category.name,
            "spent": spent,
            "limit": category.budget,
        })

    return sorted(result, key=lambda x: x["spent"], reverse=True)