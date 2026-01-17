from sqlalchemy import Column, Integer, String, ForeignKey
from sqlalchemy.orm import relationship
from database import Base
from pydantic import BaseModel, EmailStr
from typing import Optional

# ============ SQLAlchemy Models (Database) ============

class User(Base):
    __tablename__ = "users"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, nullable=False)
    email = Column(String, unique=True, nullable=False, index=True)
    phone = Column(String, nullable=False)
    password = Column(String, nullable=False)
    
    # Relation avec les contacts
    contacts = relationship("Contact", back_populates="owner", cascade="all, delete-orphan")


class Contact(Base):
    __tablename__ = "contacts"
    
    id = Column(Integer, primary_key=True, index=True)
    userId = Column(Integer, ForeignKey("users.id"), nullable=False)
    name = Column(String, nullable=False)
    phone = Column(String, nullable=False)
    email = Column(String)
    address = Column(String)
    photoPath = Column(String, nullable=True)
    whatsapp = Column(String, nullable=True)
    
    # Relation avec l'utilisateur
    owner = relationship("User", back_populates="contacts")


# ============ Pydantic Models (Validation) ============

# User schemas
class UserRegister(BaseModel):
    name: str
    email: EmailStr
    phone: str
    password: str

class UserLogin(BaseModel):
    email: EmailStr
    password: str

class UserResponse(BaseModel):
    id: int
    name: str
    email: str
    phone: str
    
    class Config:
        from_attributes = True


# Contact schemas
class ContactBase(BaseModel):
    name: str
    phone: str
    email: Optional[str] = ""
    address: Optional[str] = ""
    photoPath: Optional[str] = None
    whatsapp: Optional[str] = None

class ContactCreate(ContactBase):
    userId: int

class ContactUpdate(ContactBase):
    pass

class ContactResponse(ContactBase):
    id: int
    userId: int
    
    class Config:
        from_attributes = True