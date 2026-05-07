from fastapi import FastAPI, HTTPException, Depends, File, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from typing import List, Dict, Any
import jwt
import datetime
import bcrypt
import os
import shutil
from .database import (
    sync_db_to_memory, 
    seed_initial_data, 
    save_user_to_db,
    get_user_by_email,
    create_user,
    movies_list,
    users_dict,
    get_all_posts,
    create_post
)
from .recommend import get_recommendations_for_user
from .models import Movie, User, UserSignup, UserLogin, AuthResponse, PostCreate, MoviePost

SECRET_KEY = "super-secret-key-for-jwt"
ALGORITHM = "HS256"

def create_access_token(data: dict):
    to_encode = data.copy()
    expire = datetime.datetime.utcnow() + datetime.timedelta(days=7)
    to_encode.update({"exp": expire})
    encoded_jwt = jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)
    return encoded_jwt

app = FastAPI(title="CineSelect API")

UPLOAD_DIR = "uploads"
if not os.path.exists(UPLOAD_DIR):
    os.makedirs(UPLOAD_DIR)

app.mount("/uploads", StaticFiles(directory=UPLOAD_DIR), name="uploads")

from fastapi.security import OAuth2PasswordBearer
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="auth/login")

async def get_current_user(token: str = Depends(oauth2_scheme)):
    credentials_exception = HTTPException(
        status_code=401,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        user_id: str = payload.get("sub")
        if user_id is None:
            raise credentials_exception
        return {"sub": user_id}
    except jwt.PyJWTError:
        raise credentials_exception

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.post("/auth/signup", response_model=AuthResponse)
async def signup(user_data: UserSignup):
    existing_user = await get_user_by_email(user_data.email)
    if existing_user:
        raise HTTPException(status_code=400, detail="Email already registered")
    
    password_bytes = user_data.password.encode('utf-8')
    salt = bcrypt.gensalt()
    hashed_pw = bcrypt.hashpw(password_bytes, salt).decode('utf-8')
    new_user_dict = {
        "name": user_data.name,
        "email": user_data.email,
        "hashed_password": hashed_pw,
        "watch_history": [],
        "favorite_genres": []
    }
    
    user = await create_user(new_user_dict)
    token = create_access_token({"sub": user["id"]})
    
    return {"token": token, "user": user}

@app.post("/auth/login", response_model=AuthResponse)
async def login(credentials: UserLogin):
    user = await get_user_by_email(credentials.email)
    if not user:
        raise HTTPException(status_code=400, detail="Invalid email or password")
    
    password_bytes = credentials.password.encode('utf-8')
    hashed_bytes = user["hashed_password"].encode('utf-8')
    
    if not bcrypt.checkpw(password_bytes, hashed_bytes):
        raise HTTPException(status_code=400, detail="Invalid email or password")
    
    token = create_access_token({"sub": user["id"]})
    return {"token": token, "user": user}

@app.get("/posts", response_model=List[MoviePost])
async def get_posts():
    return await get_all_posts()

@app.post("/auth/profile-image")
async def upload_profile_image(file: UploadFile = File(...), token_data: dict = Depends(get_current_user)):
    user_id = token_data["sub"]
    user = users_dict.get(user_id)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    file_extension = os.path.splitext(file.filename)[1]
    filename = f"profile_{user_id}{file_extension}"
    file_path = os.path.join(UPLOAD_DIR, filename)

    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)

    profile_url = f"/uploads/{filename}"
    user["profile_url"] = profile_url
    await save_user_to_db(user_id)

    return {"profile_url": profile_url, "user": user}

@app.post("/posts", response_model=MoviePost)
async def add_post(post: PostCreate, token_data: dict = Depends(get_current_user)):
    user_id = token_data["sub"]
    user = users_dict.get(user_id)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    
    post_dict = post.dict()
    
    poster_url = None
    for m in movies_list:
        if m["title"].lower() == post.movie_title.lower():
            poster_url = m["posterUrl"]
            break
            
    post_dict.update({
        "user_id": user["id"],
        "user_name": user["name"],
        "user_profile_url": user.get("profile_url"),
        "timestamp": datetime.datetime.now(),
        "poster_url": poster_url
    })
    return await create_post(post_dict)

@app.on_event("startup")
async def startup_event():
    await seed_initial_data()
    await sync_db_to_memory()
    print("Database synced to memory. Total movies:", len(movies_list))

@app.get("/")
def read_root():
    return {"message": "CineSelect Backend is running!"}

@app.get("/movies", response_model=List[Movie])
def get_all_movies():
    return movies_list

@app.get("/movies/{movie_id}", response_model=Movie)
def get_movie(movie_id: str):
    for movie in movies_list:
        if movie["id"] == movie_id:
            return movie
    raise HTTPException(status_code=404, detail="Movie not found")

@app.get("/search", response_model=List[Movie])
def search_movies(query: str):
    query = query.lower()
    results = [
        movie for movie in movies_list 
        if query in movie["title"].lower() or any(query in g.lower() for g in movie["genres"])
    ]
    return results

@app.get("/users/{user_id}", response_model=User)
def get_user(user_id: str):
    if user_id in users_dict:
        return users_dict[user_id]
    raise HTTPException(status_code=404, detail="User not found")

@app.post("/users/{user_id}/history/{movie_id}")
async def add_to_watch_history(user_id: str, movie_id: str):
    if user_id not in users_dict:
        raise HTTPException(status_code=404, detail="User not found")
        
    movie_exists = any(m["id"] == movie_id for m in movies_list)
    if not movie_exists:
        raise HTTPException(status_code=404, detail="Movie not found")
        
    user = users_dict[user_id]
    if movie_id not in user["watch_history"]:
        user["watch_history"].append(movie_id)
        
    await save_user_to_db(user_id)
    
    return {"message": "Watch history updated", "history": user["watch_history"]}

@app.get("/users/{user_id}/history", response_model=List[Movie])
def get_user_watch_history(user_id: str):
    if user_id not in users_dict:
        raise HTTPException(status_code=404, detail="User not found")
        
    user = users_dict[user_id]
    history_ids = user.get("watch_history", [])
    
    history_movies = []
    for movie_id in history_ids:
        for movie in movies_list:
            if movie["id"] == movie_id:
                history_movies.append(movie)
                break
                
    return history_movies

@app.get("/recommendations/{user_id}", response_model=List[Movie])
def get_recommendations(user_id: str):
    if user_id not in users_dict:
        raise HTTPException(status_code=404, detail="User not found")
        
    recommendations = get_recommendations_for_user(user_id)
    return recommendations
