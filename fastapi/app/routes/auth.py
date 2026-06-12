from typing import Annotated
from fastapi import APIRouter, Depends, Header
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session
from app.database import get_db
from app import models
from app.schemas.auth_schemas import RegisterRequest, RegisterResponse, SignOutRequest, SignInRequest, SignInResponse
from app.exceptions import supabaseError
from supabase import create_client
from dotenv import load_dotenv
import os

from app.routes.categories import create_default_categories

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

        create_default_categories(db, user_id)
        db.commit()

        
        return {
            "message": "User created successfully", 
            "user_id": user_id, 
            "access_token" : response.session.access_token,
            "refresh_token" : response.session.refresh_token
        }

    except Exception as e:
        db.rollback()
        supabaseError(e)

@router.post("/signout")
def signOut(data: SignOutRequest):
    try:
        supabase.auth.set_session(data.access_token, "")
        supabase.auth.sign_out()

        return {"message" : "User signed out successfully"}
    except Exception as e:
        print(f"Signout failed: {e}")
        supabaseError(e)

@router.post("/signin", response_model=SignInResponse)
def signIn(data: SignInRequest):
    try:
        response = supabase.auth.sign_in_with_password({
            "email" : data.email,
            "password" : data.password
        })

        return {
            "access_token" : response.session.access_token,
            "refresh_token" : response.session.refresh_token
        }
    
    except Exception as e:
        supabaseError(e)

@router.get("/me")
def get_user(db: db_dependency, authorization: Annotated[str, Header()]):
    try:
        token = authorization.split(" ")[1]
        user = supabase.auth.get_user(token)
        user_id = user.user.id

        user_data = db.query(models.User).filter(models.User.id == user_id).first()

        return {
            "email" : user_data.email,
            "username" : user_data.username
        }

    except Exception as e:
        supabaseError(e)

@router.post("/refresh_user")
def refresh_token(refresh_token: str):
    try:
        response = supabase.auth.refresh_session(refresh_token)
        
        return {
            "access_token": response.session.access_token,
            "refresh_token": response.session.refresh_token
        }
    except Exception as e:
        supabaseError(e)