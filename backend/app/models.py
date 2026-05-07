from pydantic import BaseModel
from typing import List, Optional, Dict, Any
from datetime import datetime

class CastMember(BaseModel):
    name: str
    character: str
    profileUrl: str

class Movie(BaseModel):
    id: str
    title: str
    posterUrl: str
    backdropUrl: str
    rating: float
    genres: List[str]
    releaseYear: int
    runtimeMinutes: int
    synopsis: str
    cast: List[CastMember] = []

class User(BaseModel):
    id: str
    name: str
    email: str
    watch_history: List[str] = []
    favorite_genres: List[str] = []
    profile_url: Optional[str] = None

class UserInDB(User):
    hashed_password: str

class UserSignup(BaseModel):
    name: str
    email: str
    password: str

class UserLogin(BaseModel):
    email: str
    password: str

class AuthResponse(BaseModel):
    token: str
    user: User

class PostCreate(BaseModel):
    movie_title: str
    review_text: str
    rating: float

class MoviePost(PostCreate):
    id: str
    user_id: str
    user_name: str
    user_profile_url: Optional[str] = None
    timestamp: datetime
    poster_url: Optional[str] = None
