from datetime import datetime
from typing import Annotated
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import func
from sqlalchemy.orm import Session
from app.database import get_db
from app import models
from app.schemas.categories_schemas import CategoryRequest, CategoryResponse, EditCategoryRequest, CategoryDetailResponse
from app.exceptions import supabaseError
from supabase import create_client
from dotenv import load_dotenv
from fastapi import APIRouter, Header
import uuid
import os

load_dotenv()

supabase = create_client(os.getenv("SUPABASE_URL"), os.getenv("SUPABASE_KEY"))
db_dependency = Annotated[Session, Depends(get_db)]

router = APIRouter(tags=["categories"])

@router.post("/categories")
def add_category(data: CategoryRequest, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    category = models.Category(
        id=str(uuid.uuid4()),
        user_id=user_id,
        name=data.name,
        icon=data.icon,
        budget=data.budget,
        category_type=data.category_type
    )

    db.add(category)
    db.commit()

    return {"message" : "Category created successfully"}

@router.get("/categories", response_model=list[CategoryResponse])
def get_categories(db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    categories = db.query(models.Category).filter(models.Category.user_id == user_id).order_by(models.Category.id.asc()).all()

    return categories

@router.get("/categories/{category_id}", response_model=CategoryDetailResponse)
def get_category(category_id: str, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    category = db.query(models.Category).filter(
        models.Category.id == category_id, 
        models.Category.user_id == user_id
    ).first()

    if not category:
        raise HTTPException(status_code=404, detail="Category not found")
    
    month_start = datetime.now().replace(day=1, hour=0, minute=0, second=0, microsecond=0)
    
    spent = db.query(func.sum(models.Transaction.amount)).filter(
        models.Transaction.category_id == category_id,
        models.Transaction.date >= month_start
    ).scalar() or 0.0
    
    category.total_spent = spent 

    return category

@router.get("/categories/summary/{category_id}")
def get_category_summary(category_id: str, start_date: str, end_date: str, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    query = db.query(models.Transaction).filter(
        models.Transaction.user_id == user_id,
        models.Transaction.category_id == category_id
    )

    if start_date:
        query = query.filter(func.date(models.Transaction.date) >= start_date)
    if end_date:
        query = query.filter(func.date(models.Transaction.date) <= end_date)

    transactions = query.all()

    total_amount = sum(t.amount for t in transactions)

    return {"total_amount" : total_amount}

@router.put("/categories/{category_id}")
def update_category(category_id: str, data: EditCategoryRequest,db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    category = db.query(models.Category).filter(models.Category.id == category_id, models.Category.user_id == user_id).first()

    if not category:
            raise HTTPException(status_code=404, detail="Category not found")
    
    category.name = data.name
    category.icon = data.icon
    category.category_type = data.category_type

    db.commit()

    return {"message" : "Category updated successfully"}

@router.delete("/categories/{category_id}")
def delete_categories(category_id: str, db: db_dependency, authorization: Annotated[str, Header()]):
    token = authorization.split(" ")[1]
    user = supabase.auth.get_user(token)
    user_id = user.user.id

    category = db.query(models.Category).filter(models.Category.id == category_id, models.Category.user_id == user_id).first()

    if not category:
            raise HTTPException(status_code=404, detail="Category not found")
    
    db.delete(category)
    db.commit()

    return {"message" : "Category deleted successfully"}

def create_default_categories(db, user_id: str):
    default_categories = [
        {"name": "Groceries", "icon": "shopping_cart", "category_type": "expense"},
        {"name": "Salary", "icon": "card", "category_type": "income"},
        {"name": "Transport", "icon": "car", "category_type": "expense"},
    ]
    
    for cat in default_categories:
        new_cat = models.Category(
            user_id=user_id,
            name=cat["name"],
            icon=cat["icon"],
            category_type=cat["category_type"],
            budget=0.0
        )
        db.add(new_cat)
    