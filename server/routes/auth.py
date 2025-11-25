import bcrypt
import jwt
import uuid
from fastapi import Depends, HTTPException, APIRouter, Header
from database import get_database
from middleware.auth_middleware import auth_middleware
from models.user import User
from pydantic_schemas.user_create import UserCreate
from pydantic_schemas.user_login import UserLogin
from sqlalchemy.orm import Session, joinedload

router = APIRouter()

@router.post('/signup', status_code=201)
def signup_user(user: UserCreate, database : Session = Depends(get_database)):
    user_present = database.query(User).filter(User.email == user.email).first()
    if user_present:
        raise HTTPException(400, 'User with the same email already exists!')
    
    hashed_password = bcrypt.hashpw(user.password.encode(), bcrypt.gensalt())

    user_tobeadded = User(id = str(uuid.uuid4),name = user.name, email = user.email, password = hashed_password)
    database.add(user_tobeadded)
    database.commit()

    database.refresh(user_tobeadded)
    return user_tobeadded

@router.post('/login')
def login_user(user: UserLogin, database : Session = Depends(get_database)):
    user_present = database.query(User).filter(User.email == user.email).first()
    if not user_present:
        raise HTTPException(400, 'User with this email does not exists!')
    
    is_matched = bcrypt.checkpw(user.password.encode(), user_present.password)
    if not is_matched:
        raise HTTPException(400, 'Incorrect password!')
    
    token = jwt.encode({'id': user_present.id}, 'password_key')

    return {'token': token, 'user': user_present}

@router.get('/')
def current_user_data(database: Session = Depends(get_database), user = Depends(auth_middleware)):
    user_found = database.query(User).filter(User.id == user['id']).options(joinedload(User.favourites)).first()
    if not user_found:
        raise HTTPException(404, 'User not found!')
    return user_found