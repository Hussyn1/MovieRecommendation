import requests
import asyncio
from motor.motor_asyncio import AsyncIOMotorClient

TMDB_TOKEN = "eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI2MTYyYWNhNzA3Mjc2ZGNlNjBjNjA0NjEyMzJiZjM3ZCIsIm5iZiI6MTY5NTU1MDc0NS40Nywic3ViIjoiNjUxMDBkMTkyNmRhYzEwMTBjNzU3Njk1Iiwic2NvcGVzIjpbImFwaV9yZWFkIl0sInZlcnNpb24iOjF9.siWM8dRWtdf6-rTyeL_sDaDQeg4Sgo4T_2NvKSMIJRQ"

HEADERS = {
    "accept": "application/json",
    "Authorization": f"Bearer {TMDB_TOKEN}"
}

MONGO_DETAILS = "mongodb+srv://hussynpy:Mshhu123@cluster0.p1xxyrz.mongodb.net/"
client = AsyncIOMotorClient(MONGO_DETAILS)
db = client.cineselect
movie_collection = db.movies

def get_genre_map():
    url = "https://api.themoviedb.org/3/genre/movie/list?language=en"
    response = requests.get(url, headers=HEADERS)
    genres = response.json().get('genres', [])
    return {g['id']: g['name'] for g in genres}

def fetch_movie_cast(movie_id):
    url = f"https://api.themoviedb.org/3/movie/{movie_id}/credits?language=en-US"
    response = requests.get(url, headers=HEADERS)
    if response.status_code != 200:
        return []
    
    cast = response.json().get('cast', [])
    return [
        {
            "name": c.get('name', ''),
            "character": c.get('character', ''),
            "profileUrl": f"https://image.tmdb.org/t/p/w200{c.get('profile_path', '')}" if c.get('profile_path') else "https://ui-avatars.com/api/?name=" + c.get('name', '').replace(' ', '+')
        }
        for c in cast[:10]
    ]

def fetch_popular_movies(pages=2):
    movies = []
    genre_map = get_genre_map()
    
    for page in range(1, pages + 1):
        url = f"https://api.themoviedb.org/3/movie/popular?language=en-US&page={page}"
        response = requests.get(url, headers=HEADERS)
        
        if response.status_code != 200:
            print(f"Failed to fetch page {page}")
            continue
            
        results = response.json().get('results', [])
        
        for item in results:
            movie_id = str(item['id'])
            mapped_movie = {
                "_id": movie_id,
                "title": item.get('title', ''),
                "posterUrl": f"https://image.tmdb.org/t/p/w500{item.get('poster_path', '')}" if item.get('poster_path') else "",
                "backdropUrl": f"https://image.tmdb.org/t/p/original{item.get('backdrop_path', '')}" if item.get('backdrop_path') else "",
                "rating": round(item.get('vote_average', 0.0), 1),
                "genres": [genre_map.get(g_id, "Unknown") for g_id in item.get('genre_ids', [])],
                "releaseYear": int(item.get('release_date', '0').split('-')[0]) if item.get('release_date') else 0,
                "runtimeMinutes": 120,
                "synopsis": item.get('overview', ''),
                "cast": fetch_movie_cast(movie_id)
            }
            movies.append(mapped_movie)
            
    return movies

async def seed_database():
    print("Fetching movies from TMDB...")
    movies = fetch_popular_movies(pages=5)
    print(f"Fetched {len(movies)} movies.")
    
    if not movies:
        print("No movies to insert.")
        return

    print("Clearing existing movies in MongoDB...")
    await movie_collection.delete_many({})
    
    print("Inserting movies into MongoDB...")
    await movie_collection.insert_many(movies)
    print("Database seeding complete!")

if __name__ == "__main__":
    import sys
    if sys.platform == 'win32':
        asyncio.set_event_loop_policy(asyncio.WindowsSelectorEventLoopPolicy())
        
    asyncio.run(seed_database())
