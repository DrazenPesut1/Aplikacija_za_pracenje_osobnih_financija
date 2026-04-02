from typing import Annotated
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.database import get_db
from app import models
from app.schemas.auth_schemas import RegisterRequest, RegisterResponse, SignOutRequest, SignInRequest, SignInResponse
from app.exceptions import supabaseError
from supabase import create_client
from dotenv import load_dotenv
import os

load_dotenv()

supabase = create_client(os.getenv("SUPABASE_URL"), os.getenv("SUPABASE_KEY"))
db_dependency = Annotated[Session, Depends(get_db)]

router = APIRouter(prefix="/auth", tags=["auth"])

@router.post("/register", response_model=RegisterResponse)
def register(data: RegisterRequest, db: db_dependency):
    try:
        response = supabase.auth.sign_up({
            "email": data.email,
            "password": data.password,
        })

        user_id = response.user.id

        db.add(models.User(
            id=user_id,
            email=data.email,
            username=data.username,
        ))

        db.commit()

        return {"message": "User created successfully", "user_id": user_id, "access_token" : response.session.access_token}

    except Exception as e:
        db.rollback()
        supabaseError(e)

@router.post("/signout")
def signOut(data: SignOutRequest):
    try:
        supabase.auth.sign_out(data.access_token)
    except Exception as e:
        supabaseError(e)

@router.post("/signin", response_model=SignInResponse)
def signIn(data: SignInRequest):
    try:
        response = supabase.auth.sign_in_with_password({
            "email" : data.email,
            "password" : data.password
        })

        return {"access_token" : response.session.access_token}
    except Exception as e:
        supabaseError(e)