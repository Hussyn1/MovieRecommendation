from motor.motor_asyncio import AsyncIOMotorClient
import asyncio
from typing import List, Dict, Any
from datetime import datetime
from bson import ObjectId

movies_list: List[Dict[str, Any]] = []
users_dict: Dict[str, Dict[str, Any]] = {}

MONGO_DETAILS = "mongodb+srv://hussynpy:Mshhu123@cluster0.p1xxyrz.mongodb.net/"
client = AsyncIOMotorClient(MONGO_DETAILS)
database = client.cineselect
movie_collection = database.get_collection("movies")
user_collection = database.get_collection("users")
posts_collection = database.get_collection("posts")

async def sync_db_to_memory():
    global movies_list
    global users_dict
    
    movies_cursor = movie_collection.find({})
    movies_list.clear()
    async for movie in movies_cursor:
        movie["id"] = str(movie["_id"])
        del movie["_id"]
        movies_list.append(movie)
        
    users_cursor = user_collection.find({})
    users_dict.clear()
    async for user in users_cursor:
        user_id = str(user["_id"])
        del user["_id"]
        user["id"] = user_id
        users_dict[user_id] = user

async def save_user_to_db(user_id: str):
    if user_id in users_dict:
        user_data = users_dict[user_id].copy()
        
        if "id" in user_data:
            del user_data["id"]
        if "_id" in user_data:
            del user_data["_id"]
        
        await user_collection.update_one(
            {"_id": ObjectId(user_id)},
            {"$set": user_data},
            upsert=True
        )

async def get_user_by_email(email: str):
    for user_id, user in users_dict.items():
        if user.get("email") == email:
            return user
    
    user = await user_collection.find_one({"email": email})
    if user:
        user["id"] = str(user["_id"])
        del user["_id"]
        users_dict[user["id"]] = user
        return user
    return None

async def create_user(user_data: Dict[str, Any]):
    result = await user_collection.insert_one(user_data)
    user_id = str(result.inserted_id)
    
    user_data["id"] = user_id
    if "_id" in user_data:
        del user_data["_id"]
    users_dict[user_id] = user_data
    return user_data

async def get_all_posts():
    posts_cursor = posts_collection.find({}).sort("timestamp", -1)
    posts = []
    async for post in posts_cursor:
        post["id"] = str(post["_id"])
        del post["_id"]
        posts.append(post)
    return posts

async def create_post(post_data: Dict[str, Any]):
    result = await posts_collection.insert_one(post_data)
    post_data["id"] = str(result.inserted_id)
    if "_id" in post_data:
        del post_data["_id"]
    return post_data

async def seed_initial_data():
    if await movie_collection.count_documents({}) == 0:
        mock_movies = [
            {
                "_id": "1",
                "title": "Interstellar Echoes",
                "posterUrl": "https://images.unsplash.com/photo-1534447677768-be436bb09401?auto=format&fit=crop&q=80&w=400",
                "backdropUrl": "https://images.unsplash.com/photo-1534447677768-be436bb09401?auto=format&fit=crop&q=80&w=800",
                "rating": 9.2,
                "genres": ["Sci-Fi", "Adventure"],
                "releaseYear": 2026,
                "runtimeMinutes": 145,
                "synopsis": "A team of explorers travel through a wormhole in space in an attempt to ensure humanity's survival."
            },
            {
                "_id": "2",
                "title": "Neon Dreams",
                "posterUrl": "https://images.unsplash.com/photo-1555680202-c86f0e12f086?auto=format&fit=crop&q=80&w=400",
                "backdropUrl": "https://images.unsplash.com/photo-1555680202-c86f0e12f086?auto=format&fit=crop&q=80&w=800",
                "rating": 8.8,
                "genres": ["Action", "Cyberpunk"],
                "releaseYear": 2025,
                "runtimeMinutes": 120,
                "synopsis": "In a dystopian future, a hacker uncovers a conspiracy that threatens the entire city."
            }
        ]
        await movie_collection.insert_many(mock_movies)
        
    if await user_collection.count_documents({}) == 0:
        mock_user = {
            "_id": "user_123",
            "name": "Jane Doe",
            "email": "jane@example.com",
            "watch_history": [],
            "favorite_genres": ["Sci-Fi", "Action"]
        }
        await user_collection.insert_one(mock_user)

    await posts_collection.delete_many({})
    
    mock_posts = [
        {
            "user_id": "u1", 
            "user_name": "Alex Rivera", 
            "movie_title": "Interstellar Echoes", 
            "review_text": "The cinematography in this is just... wow. The silence of space felt so real. 🌌", 
            "rating": 5.0, 
            "timestamp": datetime.now(),
            "poster_url": "https://images.unsplash.com/photo-1534447677768-be436bb09401?auto=format&fit=crop&q=80&w=400"
        },
        {
            "user_id": "u2", 
            "user_name": "Sarah Chen", 
            "movie_title": "Neon Dreams", 
            "review_text": "Loved the soundtrack! Very 80s synth-wave vibes. Story was a bit predictable though.", 
            "rating": 3.5, 
            "timestamp": datetime.now(),
            "poster_url": "https://images.unsplash.com/photo-1555680202-c86f0e12f086?auto=format&fit=crop&q=80&w=400"
        },
        {
            "user_id": "u3", 
            "user_name": "Marcus Wright", 
            "movie_title": "The Matrix", 
            "review_text": "Still the GOAT. You take the red pill, you stay in Wonderland... 💊", 
            "rating": 5.0, 
            "timestamp": datetime.now(),
            "poster_url": "https://images.unsplash.com/photo-1585647347483-22b66260dfff?auto=format&fit=crop&q=80&w=400"
        },
        {
            "user_id": "u4", 
            "user_name": "Emma Wilson", 
            "movie_title": "Inception", 
            "review_text": "Had to watch it three times to fully get it, but it's a masterpiece of layered storytelling.", 
            "rating": 4.8, 
            "timestamp": datetime.now(),
            "poster_url": "https://images.unsplash.com/photo-1509248961158-e54f6934749c?auto=format&fit=crop&q=80&w=400"
        },
        {
            "user_id": "u5", 
            "user_name": "Liam Smith", 
            "movie_title": "Dune: Part Two", 
            "review_text": "Lisan al-Gaib! The scale of this movie is unmatched. Denis Villeneuve is a wizard.", 
            "rating": 5.0, 
            "timestamp": datetime.now(),
            "poster_url": "https://images.unsplash.com/photo-1506466010722-395aa2bef877?auto=format&fit=crop&q=80&w=400"
        },
        {
            "user_id": "u6", 
            "user_name": "Sofia Garcia", 
            "movie_title": "Spirited Away", 
            "review_text": "Every frame is a painting. Studio Ghibli never fails to touch the soul. ✨", 
            "rating": 5.0, 
            "timestamp": datetime.now(),
            "poster_url": "https://images.unsplash.com/photo-1536440136628-849c177e76a1?auto=format&fit=crop&q=80&w=400"
        },
        {
            "user_id": "u7", 
            "user_name": "David Kim", 
            "movie_title": "The Dark Knight", 
            "review_text": "Heath Ledger's Joker is peak cinema. 'Why so serious?'", 
            "rating": 4.9, 
            "timestamp": datetime.now(),
            "poster_url": "https://images.unsplash.com/photo-1478720568477-152d9b164e26?auto=format&fit=crop&q=80&w=400"
        },
        {
            "user_id": "u8", 
            "user_name": "Chloe Taylor", 
            "movie_title": "Everything Everywhere All At Once", 
            "review_text": "My brain is melted in the best way possible. Be kind, especially when you don't know what's going on.", 
            "rating": 4.7, 
            "timestamp": datetime.now(),
            "poster_url": "https://images.unsplash.com/photo-1594909122845-11baa439b7bf?auto=format&fit=crop&q=80&w=400"
        },
        {
            "user_id": "u9", 
            "user_name": "James Bond", 
            "movie_title": "No Time To Die", 
            "review_text": "A fitting end to the Craig era. Emotional and action-packed. 🍸", 
            "rating": 4.2, 
            "timestamp": datetime.now(),
            "poster_url": "https://images.unsplash.com/photo-1485846234645-a62644f84728?auto=format&fit=crop&q=80&w=400"
        },
        {
            "user_id": "u10", 
            "user_name": "Olivia Brown", 
            "movie_title": "Parasite", 
            "review_text": "The genre-switching in this is incredible. So many metaphors to unpack.", 
            "rating": 4.8, 
            "timestamp": datetime.now(),
            "poster_url": "https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?auto=format&fit=crop&q=80&w=400"
        }
    ]
    await posts_collection.insert_many(mock_posts)
