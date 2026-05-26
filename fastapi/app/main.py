from fastapi import FastAPI
from app.database import engine
from app import models
from app.routes import auth, accounts, categories, transactions, budgets, recurring_transactions, analytics

models.Base.metadata.create_all(bind=engine)

app = FastAPI()

# App Routes

app.include_router(auth.router)
app.include_router(accounts.router)
app.include_router(categories.router)
app.include_router(transactions.router)
app.include_router(budgets.router)
app.include_router(recurring_transactions.router)
app.include_router(analytics.router)