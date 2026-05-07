from typing import List, Dict, Any
from .database import movies_list, users_dict

def get_recommendations_for_user(user_id: str) -> List[Dict[str, Any]]:
    if user_id not in users_dict:
        return []
        
    user = users_dict[user_id]
    watched_movie_ids = user.get("watch_history", [])
    
    genre_counts: Dict[str, int] = {}
    
    if not watched_movie_ids:
        for genre in user.get("favorite_genres", []):
            genre_counts[genre] = 1
    else:
        for movie_id in watched_movie_ids:
            for movie in movies_list:
                if movie["id"] == movie_id:
                    for genre in movie.get("genres", []):
                        if genre in genre_counts:
                            genre_counts[genre] += 1
                        else:
                            genre_counts[genre] = 1
                    break
                    
    scored_movies: List[Dict[str, Any]] = []
    
    for movie in movies_list:
        if movie["id"] in watched_movie_ids:
            continue
            
        score = 0
        for genre in movie.get("genres", []):
            if genre in genre_counts:
                score += genre_counts[genre]
                
        scored_movies.append({
            "movie": movie,
            "score": score
        })
        
    scored_movies.sort(key=lambda x: x["score"], reverse=True)
    
    top_recommendations = [item["movie"] for item in scored_movies[:10]]
    
    return top_recommendations
