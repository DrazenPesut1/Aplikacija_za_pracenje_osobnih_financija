from fastapi import FastAPI, Depends, HTTPException
from sqlalchemy.orm import Session
from pydantic import BaseModel
from app.database import get_db, engine
from app import models
from supabase import create_client
from dotenv import load_dotenv 
import os

load_dotenv()

models.Base.metadata.create_all(bind=engine)

app = FastAPI()

supabase = create_client(os.getenv("SUPABASE_URL"), os.getenv("SUPABASE_KEY"))

class RegisterRequest(BaseModel):
    email: str
    password: str
    username: str

@app.post("/auth/register")
def register(data: RegisterRequest, db: Session = Depends(get_db)):
    try:
        response = supabase.auth.sign_up({
            "email": data.email,
            "password": data.password,
        })

        user_id = response.user.id

        db_user = models.User(
            id=user_id,
            email=data.email,
            username=data.username,
        )
        db.add(db_user)
        db.commit()

        return {"message": "User created successfully", "user_id": user_id}

    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=400, detail=str(e))