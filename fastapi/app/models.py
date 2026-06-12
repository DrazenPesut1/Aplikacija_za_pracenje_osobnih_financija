import uuid
from sqlalchemy import Column, String, DateTime, Integer, Float, ForeignKey, Boolean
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
    savings_accounts = relationship("SavingsAccount", back_populates="owner")
    debts = relationship("Debt", back_populates="owner")
    categories = relationship("Category", back_populates="owner")
    monthly_budgets = relationship("MonthlyBudget", back_populates="owner")
    recurring_transactions = relationship("RecurringTransaction", back_populates="owner")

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
    created_at = Column(DateTime, server_default=func.now())

    owner = relationship("User", back_populates="financial_accounts")
    transactions = relationship("Transaction", back_populates="account", cascade="all, delete-orphan")
    recurring_transactions = relationship("RecurringTransaction", back_populates="account", cascade="all, delete-orphan")

class SavingsAccount(Base):
    __tablename__ = "savings_accounts"

    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    name = Column(String, nullable=False)
    amount_saved = Column(Float, nullable=False, default=0.0)
    goal = Column(Float, nullable=False)
    created_at = Column(DateTime, server_default=func.now())

    owner = relationship("User", back_populates="savings_accounts")

class Debt(Base):
    __tablename__ = "debts"

    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    name = Column(String, nullable=False)
    amount = Column(Float, nullable=False)
    paid_off = Column(Float, nullable=False, default=0.0)
    created_at = Column(DateTime, server_default=func.now())

    owner = relationship("User", back_populates="debts") 

class Category(Base):
    __tablename__ = "categories"

    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    name = Column(String, nullable=False)
    icon = Column(String, nullable=False)
    budget = Column(Float, nullable=False)
    category_type = Column(String, nullable=False)
    created_at = Column(DateTime, server_default=func.now())

    owner = relationship("User", back_populates="categories")
    transactions = relationship("Transaction", back_populates="category", cascade="all, delete-orphan")
    recurring_transactions = relationship("RecurringTransaction", back_populates="category", cascade="all, delete-orphan")

class Transaction(Base):
    __tablename__ = "transactions"

    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    amount = Column(Float, nullable=False)
    description = Column(String, nullable=True)
    date = Column(DateTime(timezone=True), default=lambda: datetime.now(timezone.utc))
    created_at = Column(DateTime, server_default=func.now())

    category_id = Column(String, ForeignKey("categories.id"), nullable=False)
    account_id = Column(String, ForeignKey("financial_accounts.id"), nullable=False)

    category = relationship("Category", back_populates="transactions")
    account = relationship("FinancialAccount", back_populates="transactions")

class MonthlyBudget(Base):
    __tablename__ = "monthly_budgets"

    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    limit = Column(Float, nullable=False)
    month = Column(DateTime(timezone=True), default=lambda: datetime.now(timezone.utc))
    created_at = Column(DateTime, server_default=func.now())

    owner = relationship("User", back_populates="monthly_budgets")

class RecurringTransaction(Base): 
    __tablename__ = "recurring_transactions"  

    id = Column(String, primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    account_id = Column(String, ForeignKey("financial_accounts.id"), nullable=False)
    category_id = Column(String, ForeignKey("categories.id"), nullable=False)

    amount = Column(Float, nullable=False)
    description = Column(String, nullable=False)
    frequency = Column(String, nullable=False) 

    start_date = Column(DateTime(timezone=True), nullable=False)
    next_due_date = Column(DateTime(timezone=True), nullable=False)
    last_processed = Column(DateTime(timezone=True), nullable=True)

    created_at = Column(DateTime, server_default=func.now())

    is_active = Column(Boolean, default=True)

    owner = relationship("User", back_populates="recurring_transactions")
    account = relationship("FinancialAccount", back_populates="recurring_transactions")
    category = relationship("Category", back_populates="recurring_transactions")