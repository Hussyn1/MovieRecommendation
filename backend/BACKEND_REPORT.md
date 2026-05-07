# 📑 CineSelect Backend: Comprehensive Technical Report

This document provides a detailed overview of the backend architecture, technologies, and implementation logic for the CineSelect Movie Recommendation App.

---

## 1. Project Overview
The CineSelect backend is a high-performance REST API built using **Python** and **FastAPI**. It manages movie data, user authentication, social community features, and a custom-built recommendation engine.

---

## 2. Core Technologies Used
*   **FastAPI**: Chosen for its speed, automatic Swagger documentation, and native support for asynchronous programming.
*   **MongoDB (Motor Driver)**: A NoSQL database used for persistent storage. The `motor` driver allows for non-blocking I/O operations, ensuring the server can handle multiple requests simultaneously.
*   **Bcrypt**: Used for industry-standard password hashing and security.
*   **PyJWT**: Used to generate and verify JSON Web Tokens for session management.
*   **Pydantic**: Provides data validation and settings management using Python type annotations.

---

## 3. Data Structures & Logic (The "Why")

### 📥 In-Memory Synchronization (`database.py`)
To maximize performance, the backend uses a hybrid storage approach:
1.  **MongoDB** serves as the "Source of Truth."
2.  **Python Native Structures** serve as a high-speed cache.

*   **`movies_list` (List of Dictionaries)**:
    *   **Usage**: Stores the entire library of movie objects.
    *   **Benefit**: When a user searches for a movie or the recommendation engine runs, it iterates through this list in RAM. This is thousands of times faster than performing a database "Lookup" or "Join" operation.
*   **`users_dict` (Dictionary of Dictionaries)**:
    *   **Usage**: Maps `user_id` -> `User Object`.
    *   **Benefit**: Provides **O(1) complexity** for user lookups. When an API call arrives with a token, the backend finds the user's data instantly using their ID as a key.

---

## 4. Authentication & Security Implementation

### 🛡️ Bcrypt Password Hashing
We never store plain-text passwords. When a user signs up:
1.  A random **Salt** is generated.
2.  The password is encoded and combined with the salt.
3.  **Bcrypt** hashes the combination through multiple rounds.
4.  The result is stored in MongoDB.
*   *Why?* Even if the database is leaked, the original passwords cannot be recovered.

### 🔑 JWT (JSON Web Tokens)
*   **Login**: Upon successful password verification, the server issues a signed JWT.
*   **Persistence**: The Flutter app stores this token. For every subsequent request, the app sends the token in the `Authorization` header.
*   **Verification**: The backend decodes the token using a `SECRET_KEY` to verify the user's identity without needing to query the password again.

---

## 5. Recommendation Engine Algorithm (`recommend.py`)
The engine uses a **Genre-Frequency Content Filtering** approach:
1.  **Input**: The user's `watch_history` (list of movie IDs).
2.  **Counting**: It iterates through the history and counts genre occurrences using a dictionary (e.g., `Sci-Fi: 12, Drama: 4`).
3.  **Scoring**: It calculates a score for every movie in the `movies_list` that the user hasn't watched yet.
4.  **Result**: The list is sorted by the highest score, and the top 10 movies are returned.

---

## 6. API Endpoints & Components

### 👤 Authentication (`/auth`)
*   `POST /auth/signup`: Validates data, hashes password, creates user in DB and Memory.
*   `POST /auth/login`: Verifies credentials and issues JWT.

### 🎬 Movies (`/movies`)
*   `GET /movies`: Returns the full `movies_list`.
*   `GET /movies/{id}`: Direct index lookup for details.
*   `GET /search?query=...`: List comprehension filtering based on title and genres.

### 👥 Community (`/posts`)
*   `GET /posts`: Fetches reviews and ratings from MongoDB, sorted by timestamp.
*   `POST /posts`: Allows authenticated users to share their thoughts on movies.

### ⚙️ System Features
*   **CORS Middleware**: Configured to allow the Flutter mobile app and web frontend to communicate with the server without security blocks.
*   **Startup Seeding**: Automatically populates the database with initial movies and posts if it's empty, ensuring the app is never "blank."

---

## 7. Data Models (Pydantic)
Every piece of data is strictly typed to prevent errors:
*   `Movie`: Structure for movie details, ratings, and cast.
*   `User`: Structure for name, email, and watch history.
*   `MoviePost`: Structure for community reviews including timestamps and user metadata.

---

### Conclusion
The CineSelect backend is designed for **efficiency** and **security**. By combining the scalability of MongoDB with the speed of Python's native Lists and Dictionaries, we've created a system that provides instant recommendations and a smooth user experience.
