import uuid
from sqlalchemy import Column, String, DateTime, Integer, Float, ForeignKey, Table
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship
from app.database import Base
from datetime import datetime, timezone

class User(Base):
    __tablename__ = "users"
    
    id = Column(String, primary_key=True)
    email = Column(String, unique=True, nullable=False)
    username = Column(String, unique=True, nullable=False)
    avatar_url = Column(String, nullable=True)
    created_at = Column(DateTime, server_default=func.now())

    financial_accounts = relationship("FinancialAccount", back_populates="owner")
    categories = relationship("Category", back_populates="owner")
    monthly_budgets = relationship("MonthlyBudget", back_populates="owner")

class FinancialAccount(Base):
    __tablename__ = "financial_accounts"
    
    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    name = Column(String, nullable=False)
    balance = Column(Float, nullable=False, default=0.0)
    color = Column(String, nullable=False)
    icon = Column(String, nullable=True)
    last_four_digits = Column(String, nullable=True)
    account_type = Column(String, nullable=False)

    owner = relationship("User", back_populates="financial_accounts")
    transactions = relationship("Transaction", back_populates="account")

class Category(Base):
    __tablename__ = "categories"

    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    name = Column(String, nullable=False)
    icon = Column(String, nullable=False)
    budget = Column(Float, nullable=False)
    category_type = Column(String, nullable=False)

    owner = relationship("User", back_populates="categories")
    transactions = relationship("Transaction", back_populates="category", cascade="all, delete-orphan")

class Transaction(Base):
    __tablename__ = "transactions"

    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    amount = Column(Float, nullable=False)
    description = Column(String, nullable=True)
    date = Column(DateTime(timezone=True), default=datetime.now(timezone.utc))

    category_id = Column(String, ForeignKey("categories.id"), nullable=False)
    account_id = Column(String, ForeignKey("financial_accounts.id"), nullable=False)

    category = relationship("Category", back_populates="transactions")
    account = relationship("FinancialAccount", back_populates="transactions")

class MonthlyBudget(Base):
    __tablename__ = "monthly_budgets"

    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    limit = Column(Float, nullable=False)
    month = Column(DateTime(timezone=True), default=datetime.now(timezone.utc))

    owner = relationship("User", back_populates="monthly_budgets")