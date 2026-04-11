from typing import Annotated
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.database import get_db
from app import models
from app.schemas.account_schemas import FinancialAccountRequest, FinancialAccountResponse
from app.exceptions import supabaseError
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

    accounts = db.query(models.FinancialAccount).filter(models.FinancialAccount.user_id == user_id).all()

    return accounts
