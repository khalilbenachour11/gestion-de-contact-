from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from typing import List

from database import engine, get_db
from models import Base, User, Contact
from models import UserRegister, UserLogin, UserResponse
from models import ContactCreate, ContactUpdate, ContactResponse

# Créer les tables dans la base de données
Base.metadata.create_all(bind=engine)

app = FastAPI(
    title="Contacts Management API",
    description="API complète pour la gestion de contacts avec authentification",
    version="1.0.0"
)

# Configuration CORS pour Flutter
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ============ ENDPOINTS AUTH ============

@app.get("/")
def root():
    """Page d'accueil de l'API"""
    return {
        "message": "Contact Management API",
        "version": "1.0.0",
        "endpoints": {
            "auth": {
                "POST /auth/register": "Créer un compte",
                "POST /auth/login": "Se connecter"
            },
            "contacts": {
                "GET /contacts/{userId}": "Liste des contacts d'un utilisateur",
                "POST /contacts": "Ajouter un contact",
                "PUT /contacts/{id}": "Modifier un contact",
                "DELETE /contacts/{id}": "Supprimer un contact"
            }
        }
    }

@app.post("/auth/register", response_model=UserResponse, status_code=status.HTTP_201_CREATED)
def register(user_data: UserRegister, db: Session = Depends(get_db)):
    """
    Créer un nouveau compte utilisateur
    
    - **name**: Nom complet
    - **email**: Email (unique)
    - **phone**: Numéro de téléphone
    - **password**: Mot de passe
    """
    # Vérifier si l'email existe déjà
    existing_user = db.query(User).filter(User.email == user_data.email).first()
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Email already used"
        )
    
    # Créer le nouvel utilisateur
    new_user = User(
        name=user_data.name,
        email=user_data.email,
        phone=user_data.phone,
        password=user_data.password  # En production: hasher le mot de passe!
    )
    
    db.add(new_user)
    db.commit()
    db.refresh(new_user)
    
    return new_user

@app.post("/auth/login", response_model=UserResponse)
def login(credentials: UserLogin, db: Session = Depends(get_db)):
    """
    Se connecter à l'application
    
    - **email**: Email de l'utilisateur
    - **password**: Mot de passe
    """
    user = db.query(User).filter(
        User.email == credentials.email,
        User.password == credentials.password
    ).first()
    
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password"
        )
    
    return user

# ============ ENDPOINTS CONTACTS ============

@app.get("/contacts/{userId}", response_model=List[ContactResponse])
def get_user_contacts(userId: int, db: Session = Depends(get_db)):
    """
    Récupérer tous les contacts d'un utilisateur
    
    - **userId**: ID de l'utilisateur
    """
    # Vérifier que l'utilisateur existe
    user = db.query(User).filter(User.id == userId).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )
    
    contacts = db.query(Contact).filter(Contact.userId == userId).order_by(Contact.name).all()
    return contacts

@app.post("/contacts", response_model=ContactResponse, status_code=status.HTTP_201_CREATED)
def create_contact(contact_data: ContactCreate, db: Session = Depends(get_db)):
    """
    Ajouter un nouveau contact
    
    - **userId**: ID du propriétaire
    - **name**: Nom du contact
    - **phone**: Numéro de téléphone
    - **email**: Email (optionnel)
    - **address**: Adresse (optionnel)
    - **photoPath**: Chemin de la photo (optionnel)
    - **whatsapp**: Numéro WhatsApp (optionnel)
    """
    # Vérifier que l'utilisateur existe
    user = db.query(User).filter(User.id == contact_data.userId).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )
    
    # Créer le contact
    new_contact = Contact(
        userId=contact_data.userId,
        name=contact_data.name,
        phone=contact_data.phone,
        email=contact_data.email or "",
        address=contact_data.address or "",
        photoPath=contact_data.photoPath,
        whatsapp=contact_data.whatsapp
    )
    
    db.add(new_contact)
    db.commit()
    db.refresh(new_contact)
    
    return new_contact

@app.put("/contacts/{contact_id}", response_model=ContactResponse)
def update_contact(
    contact_id: int,
    contact_data: ContactUpdate,
    db: Session = Depends(get_db)
):
    """
    Modifier un contact existant
    
    - **contact_id**: ID du contact à modifier
    """
    contact = db.query(Contact).filter(Contact.id == contact_id).first()
    
    if not contact:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Contact not found"
        )
    
    # Mettre à jour les champs
    contact.name = contact_data.name
    contact.phone = contact_data.phone
    contact.email = contact_data.email or ""
    contact.address = contact_data.address or ""
    contact.photoPath = contact_data.photoPath
    contact.whatsapp = contact_data.whatsapp
    
    db.commit()
    db.refresh(contact)
    
    return contact

@app.delete("/contacts/{contact_id}", status_code=status.HTTP_200_OK)
def delete_contact(contact_id: int, db: Session = Depends(get_db)):
    """
    Supprimer un contact
    
    - **contact_id**: ID du contact à supprimer
    """
    contact = db.query(Contact).filter(Contact.id == contact_id).first()
    
    if not contact:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Contact not found"
        )
    
    db.delete(contact)
    db.commit()
    
    return {
        "message": "Contact deleted successfully",
        "id": contact_id
    }

# ============ ENDPOINTS DE DEBUG (optionnel) ============

@app.get("/debug/users", response_model=List[UserResponse])
def debug_users(db: Session = Depends(get_db)):
    """Debug: Liste tous les utilisateurs"""
    return db.query(User).all()

@app.get("/debug/contacts", response_model=List[ContactResponse])
def debug_contacts(db: Session = Depends(get_db)):
    """Debug: Liste tous les contacts"""
    return db.query(Contact).all()

if __name__ == "__main__":
    import uvicorn
    print("🚀 Démarrage du serveur Contact Management API...")
    print("📚 Documentation: http://localhost:8000/docs")
    print("🔍 Debug users: http://localhost:8000/debug/users")
    print("🔍 Debug contacts: http://localhost:8000/debug/contacts")
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)