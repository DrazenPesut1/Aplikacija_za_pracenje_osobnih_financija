from datetime import datetime, time
from typing import Annotated, Optional
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import extract, func
from sqlalchemy.orm import Session
from app.database import get_db
from app import models
from app.schemas.budget_schemas import MonthlyBudgetRequest, MonthlyBudgetResponse, CategoryMonthlyBudgetRequest
from app.exceptions import supabaseError, not_found
from supabase import create_client
from dotenv import load_dotenv
from fastapi import APIRouter, Header
import uuid
import os

load_dotenv()

supabase = create_client(os.getenv("SUPABASE_URL"), os.getenv("SUPABASE_KEY"))
db_dependency = Annotated[Session, Depends(get_db)]

router = APIRouter(tags=["budgets"], prefix="/budgets")

@router.post("/monthly")
def add_monthly_budgets(data: MonthlyBudgetRequest, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    target_month = data.month.replace(day=1, hour=0, minute=0, second=0, microsecond=0)

    existing_budget = db.query(models.MonthlyBudget).filter(
        models.MonthlyBudget.user_id == user_id,
        models.MonthlyBudget.month == target_month
    ).first()

    if existing_budget:
        existing_budget.limit = data.limit
        db.commit()

        message = "Monthly budget updated successfully"
    else:
        new_budget = models.MonthlyBudget(
            id=str(uuid.uuid4()),
            user_id=user_id,
            limit=data.limit,
            month=target_month
        )
        db.add(new_budget)
        db.commit()
        db.refresh(new_budget)
        
        message = "Monthly budget added successfully"

        
    return {"message" : message}

@router.get("/monthly", response_model=MonthlyBudgetResponse)
def get_monthly_budget(month: datetime, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    target_month = month.replace(day=1, hour=0, minute=0, second=0, microsecond=0)

    budget = db.query(models.MonthlyBudget).filter(
        models.MonthlyBudget.user_id == user_id,
        models.MonthlyBudget.month == target_month
    ).first()

    total_spent = db.query(func.sum(models.Transaction.amount)).join(models.Category).filter(
        models.Transaction.user_id == user_id,
        models.Category.category_type == "expense",
        extract('month', models.Transaction.date) == target_month.month,
        extract('year', models.Transaction.date) == target_month.year
    ).scalar() or 0.0

    return {
        "limit": budget.limit if budget else 0.0,
        "total_spent": abs(total_spent), 
    }

@router.put("/categories/{category_id}")
def update_category_budget(category_id: str, data: dict, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    category = db.query(models.Category).filter(
        models.Category.id == category_id, 
        models.Category.user_id == user_id
    ).first()

    if not category:
        raise HTTPException(status_code=404, detail="Category not found")

    category.budget = data["limit"]
    
    db.commit()
    db.refresh(category)

    return {"message": "Category budget updated successfully"}


    