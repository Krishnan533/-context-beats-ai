# Context Beats AI — AI-Powered Context-Aware Music Recommendation System

> **A real-time, context-aware music recommendation engine that adapts song choices based on live weather, location geofences, physical activity sensors, NLP mood analysis, and Spotify Web API previews.**

---

## 📌 Overview

Traditional music recommendation platforms rely heavily on static playlists or historical listening logs. However, listener preferences shift dynamically based on real-world context — listening to acoustic folk on a rainy morning requires a vastly different mood match than sprinting during an intense gym workout or driving on a highway at night.

**Context Beats AI** solves the context-blind music recommendation problem. By pairing a Flutter mobile/web client with a FastAPI backend and a hybrid machine learning engine (TF-IDF Content-Based + KNN Collaborative Filtering), the system auto-senses the user's environment in real-time. It streams 30-second Spotify preview audio, provides single-tap Spotify links, and adapts playlist rankings on the fly.

---

## ✨ Key Features

- **🧠 Hybrid ML Recommendation Engine (V3)**: Combines **TF-IDF + Cosine Similarity** content matching with **K-Nearest Neighbors (KNN)** collaborative filtering. Includes automatic cold-start fallback for new users.
- **🛰️ Live Auto-Sensing Context Collection**: Automatically polls real-time GPS coordinates, OpenWeather live APIs, and accelerometer motion metrics.
- **🏃 Activity & Driving Detection**: Real-time motion variance classification (Stationary, Walking, Running) with sustained >15 km/h driving speed overrides.
- **📍 Geofence Context Detection**: Automatic Haversine distance detection for Home, College, and Gym geofence boundaries.
- **🎧 Spotify Web API Integration**: Pre-enriches song metadata with official 30-second Spotify preview MP3 clips, high-res album artwork, and direct "Open in Spotify" links.
- **⚡ Priority Special Modes**: Multi-tier priority resolution system for **Emergency/Relax Mode** (storms/stress), **Travel Mode**, **Festival Mode** (Diwali/Pongal calendar triggers), and **Voice Commands**.
- **🔄 Dynamic Feedback Learning Loop**: Real-time weight adjustment based on user `like`, `skip`, and `repeat` actions.
- **🛡️ Developer Debug Mode & Battery Optimization**: Toggleable debug simulator controls, 100m location distance filters, 30s activity debouncing, and app lifecycle pause/resume guards.

---

## 🏗️ System Architecture

```mermaid
flowchart TD
    subgraph MobileClient ["Flutter Mobile / Web App"]
        Sensors["GPS & Accelerometer (sensors_plus / geolocator)"]
        UI["Flutter Glassmorphic UI (Provider)"]
        AudioPlayer["Mini Audio Player (just_audio)"]
    end

    subgraph ExternalAPIs ["External Services"]
        WeatherAPI["OpenWeather API"]
        SpotifyAPI["Spotify Web API"]
    end

    subgraph BackendService ["FastAPI Recommendation Server"]
        Router["FastAPI Router /api/recommend"]
        NLP["NLP Mood Text Analyzer"]
        SpecialModes["Special Modes Resolver"]
        
        subgraph MLEngine ["Hybrid ML Engine V3"]
            ContentEngine["TF-IDF Content-Based Filter"]
            CollabEngine["KNN Collaborative Filter"]
            FeedbackLoop["User Feedback Multiplier"]
        end
    end

    Sensors --> UI
    UI -->|POST /api/recommend| Router
    WeatherAPI -->|Live Weather Data| Router
    Router --> NLP
    Router --> SpecialModes
    SpecialModes --> MLEngine
    ContentEngine --> MLEngine
    CollabEngine --> MLEngine
    FeedbackLoop --> MLEngine
    MLEngine --> Router
    SpotifyAPI -->|30s Preview & Album Art| AudioPlayer
    Router -->|JSON Ranked Recommendations| UI
```

---

## 🛠️ Tech Stack

| Component | Technology / Library | Purpose |
| :--- | :--- | :--- |
| **Frontend Framework** | Flutter 3.x (Dart) | Cross-platform Mobile & Web UI |
| **State Management** | Provider | Reactive application state management |
| **Device Sensors** | `geolocator`, `sensors_plus`, `permission_handler` | GPS location, accelerometer, and permission handling |
| **Audio & Launchers** | `just_audio`, `url_launcher` | 30s Spotify preview playback & external app launching |
| **Backend Framework** | Python 3.11, FastAPI, Uvicorn | High-performance RESTful API endpoints |
| **Machine Learning** | Scikit-Learn, Pandas, NumPy | TF-IDF, Cosine Similarity & KNN Collaborative Filtering |
| **External APIs** | Spotify Web API, OpenWeather API | Music metadata, preview clips & live weather |
| **Test Suite** | Pytest | Automated unit & integration testing (20/20 Passing) |

---

## 🖼️ Screenshots

| Home Screen & Live Ranks | Special Mode Banner | Settings & Geofences |
| :---: | :---: | :---: |
| *[Add Home Screen Screenshot Here]* | *[Add Special Mode Banner Screenshot Here]* | *[Add Settings Screen Screenshot Here]* |

---

## 🚀 Setup & Installation Instructions

### 1. Backend Setup

```bash
# 1. Navigate to backend directory
cd backend

# 2. Create virtual environment & install dependencies
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt

# 3. Setup environment variables
cp .env.example .env
# Edit .env file and set SPOTIFY_CLIENT_ID and SPOTIFY_CLIENT_SECRET

# 4. Optional: Run Spotify dataset enrichment script
python scripts/enrich_songs_with_spotify.py

# 5. Start FastAPI Backend Server
python -m uvicorn app.main:app --port 8000 --reload
```

Once running, interactive Swagger API documentation will be available at: `http://localhost:8000/docs`.

### 2. Frontend Setup

```bash
# 1. Navigate to frontend directory
cd frontend

# 2. Install Flutter packages
flutter pub get

# 3. Run Flutter App (Chrome Web or USB Mobile Device)
flutter run -d chrome
```

---

## 📡 API Endpoints Summary

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `POST` | `/api/recommend` | Main endpoint returning context-aware ranked music recommendations |
| `POST` | `/api/feedback` | Records `like`, `skip`, or `repeat` user actions to adjust ML weights |
| `POST` | `/api/context/mood` | NLP text analyzer classifying mood and target energy |
| `GET` | `/api/context/weather` | Returns current weather fallback/live status |
| `POST` | `/api/model/retrain` | Triggers retraining of the hybrid ML recommendation model |
| `GET` | `/docs` | Interactive Swagger API documentation |

---

## 🧪 Testing

The backend includes a comprehensive automated test suite verifying ML algorithms, cold-start fallback logic, context priority resolution, and API routers.

```bash
cd backend
python -m pytest
```

**Test Status**: **20 / 20 Tests Passed (100% Pass Rate)**

---

## 🔮 Future Enhancements

- **📷 Facial Emotion Detection**: On-device camera analysis using OpenCV / MediaPipe for instant mood detection.
- **⌚ Smartwatch HR Integration**: WearOS / Apple Watch heart-rate telemetry for real-time workout intensity tracking.
- **🔑 Full Spotify OAuth & Web Playback SDK**: Full-length track playback for authenticated Spotify Premium users.

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for details.
