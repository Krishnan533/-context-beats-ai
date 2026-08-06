# Context Beats AI — Backend Service & ML Engine

FastAPI backend service delivering real-time context-aware music recommendations driven by a Phase 3 Hybrid Machine Learning Engine (TF-IDF Content-Based Filtering + K-Nearest Neighbors Collaborative Filtering).

---

## 📂 Folder Structure

```
backend/
├── app/
│   ├── main.py                     # FastAPI application entry point & CORS configuration
│   ├── config/                     # System constants & application settings
│   ├── data/
│   │   ├── songs_dataset.json      # Pre-enriched 15-track seed dataset
│   │   ├── synthetic_interactions.json # Interaction logs for collaborative filtering
│   │   └── festival_calendar.json  # Regional festival calendar mappings
│   ├── routers/
│   │   ├── recommend.py            # POST /api/recommend & POST /api/feedback endpoints
│   │   ├── context.py              # Weather, activity, and mood API endpoints
│   │   ├── special_modes.py        # Special modes resolution endpoints
│   │   └── ml_admin.py             # Model retraining & status endpoints
│   └── services/
│       ├── ml_recommender.py       # HybridEngineV3 (Content + Collaborative + Cold-Start)
│       ├── spotify_service.py      # Spotify Accounts & Search Client Credentials API
│       ├── nlp_service.py          # Mood text NLP sentiment & energy classifier
│       ├── weather_service.py      # Live OpenWeather API fallback service
│       ├── special_modes_resolver.py # Emergency > Voice > Travel > Festival priority logic
│       └── firebase_service.py     # Firestore telemetry logger
├── scripts/
│   └── enrich_songs_with_spotify.py # One-time Spotify preview & album art enrichment
├── tests/
│   ├── test_context.py             # Context endpoint tests
│   ├── test_ml_engine.py           # Core ML Hybrid Engine unit tests
│   ├── test_recommend.py           # Recommendation API integration tests
│   └── test_special_modes.py       # Priority resolution tests
├── .env.example                    # Environment variable template
└── requirements.txt                # Python dependencies
```

---

## 🧠 Hybrid Recommendation ML Engine V3

The recommendation engine combines two machine learning approaches:

### 1. Content-Based Filtering (`ContentBasedEngine`)
- Vectorizes track attributes (`genre`, `tags.weather`, `tags.time_of_day`, `tags.activity`, `tags.mood`) using `scikit-learn`'s `TfidfVectorizer`.
- Calculates cosine similarity between the current context vector and track vectors.
- Applies an energy-matching multiplier (`1.0 - abs(song_energy - target_energy) * 0.35`).

### 2. Collaborative Filtering (`CollaborativeEngine`)
- Builds a user-item engagement matrix from interaction logs (`like` = 2, `skip` = 0, `repeat` = 1).
- Fits a `NearestNeighbors` model with cosine metric to discover similar user preference profiles.

### 3. Cold Start Fallback
- If a user has fewer than 10 logged interactions, the engine automatically adjusts alpha weight to `1.0` (pure Content-Based Filtering), preventing cold-start failure for new users.

---

## 🔑 Environment Variables (`.env`)

Create a `.env` file in the `backend/` directory:

```env
SPOTIFY_CLIENT_ID=your_spotify_client_id
SPOTIFY_CLIENT_SECRET=your_spotify_client_secret
OPENWEATHER_API_KEY=your_openweather_api_key
```

### Spotify Dataset Enrichment Script

To populate real 30-second Spotify preview clips and album artwork:

```bash
python scripts/enrich_songs_with_spotify.py
```

---

## 🧪 Running Tests

Run the Pytest suite from the `backend/` directory:

```bash
python -m pytest
```

Status: **20 / 20 Tests Passing**
