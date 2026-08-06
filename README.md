# Context Beats AI 🎧

An intelligent, context-aware music recommendation engine built with **FastAPI**, **Scikit-Learn**, and **Flutter**.

Unlike traditional music recommender systems that rely solely on historical listening habits, **Context Beats AI** dynamically adapts recommendation rankings in real time using ambient context—including real-time weather conditions, physical activity (via accelerometer motion variance), time of day, location geofencing, and NLP sentiment analysis.

---

## 🌟 Architecture Overview

The system uses a hybrid recommendation approach combining content-based feature filtering with collaborative user preference learning:

```mermaid
flowchart TD
    subgraph Client ["Flutter Mobile & Web Client"]
        A[GPS & Geofence Sensor] -->|Location & Speed| G[Context Aggregator]
        B[Accelerometer Sensor] -->|Variance / Activity| G
        C[Weather API] -->|Temp / Condition| G
        D[NLP Mood Input] -->|User Text| G
    end

    subgraph Service ["FastAPI Recommendation Service"]
        G -->|POST /api/recommend| H[Special Modes Priority Resolver]
        H -->|Normal Flow| I[Hybrid ML Recommender Engine]
        H -->|Override| J[Priority Mode: Emergency / Travel / Voice]
        
        subgraph Engine ["ML Engine Core"]
            I --> K[TF-IDF Content Filter]
            I --> L[KNN Collaborative Filter]
            K & L --> M[Weighted Score Fusion & Feedback Multiplier]
        end
    end

    subgraph Output ["Playback & Delivery"]
        M --> N[Spotify Web API Service]
        N -->|30s MP3 Preview Clips & Album Artwork| O[Flutter Player UI]
    end
```

---

## ⚡ Key Features

- **Hybrid Machine Learning Engine**: Combines TF-IDF vector cosine similarity for track metadata matching with K-Nearest Neighbors (KNN) for collaborative user pattern matching. Handles cold-start users gracefully by prioritizing content features until sufficient interaction data is collected.
- **Real-Time Sensor Integration**: Leverages mobile device sensors (Accelerometer & GPS) to classify activity (`stationary`, `walking`, `running`, `driving`) and geofenced locations (`Home`, `College`, `Gym`).
- **Special Mode Priority Engine**: Hierarchical priority resolver that handles overrides such as Emergency Relax mode (during severe weather or high stress), Voice Shortcuts, and Travel mode (speeds $> 15\text{ km/h}$).
- **Spotify Web API Integration**: Audio streaming layer supporting 30-second preview audio playback, high-resolution album artwork, and direct Spotify deep links.
- **Natural Language Processing (NLP)**: Analyzes user-entered mood text to extract sentiment polarity and target audio energy levels.
- **Feedback Loop**: Dynamically adjusts item recommendation weights based on real-time user interactions (`like` / `skip`).

---

## 🛠️ Tech Stack

| Layer | Technologies Used |
| :--- | :--- |
| **Backend API** | Python 3.11, FastAPI, Uvicorn, Pydantic |
| **Machine Learning** | Scikit-Learn (TF-IDF Vectorizer, NearestNeighbors), Pandas, NumPy |
| **Frontend Mobile / Web** | Flutter 3.x, Dart, Provider State Management |
| **Audio & Media** | `just_audio`, Spotify Web API |
| **Sensors & Permissions** | `geolocator`, `sensors_plus`, `permission_handler` |
| **Testing** | Pytest, FastAPI TestClient |

---

## 🚀 Quick Start Guide

### Prerequisites
- Python 3.10+
- Flutter 3.x SDK
- Git

### 1. Backend Setup

```bash
# Clone the repository
git clone https://github.com/Krishnan533/-context-beats-ai.git
cd -context-beats-ai/backend

# Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Start FastAPI server
python -m uvicorn app.main:app --port 8000 --reload
```

Backend Swagger documentation will be available at `http://127.0.0.1:8000/docs`.

### 2. Frontend Setup

```bash
cd ../frontend

# Fetch Flutter dependencies
flutter pub get

# Run on Chrome or connected device
flutter run -d chrome
```

---

## 🧪 Running Tests

To run the automated test suite covering ML scoring, priority mode resolution, NLP sentiment analysis, and API endpoints:

```bash
cd backend
python -m pytest
```

---

## 📁 Repository Structure

```
.
├── backend/
│   ├── app/
│   │   ├── data/           # Song catalog & interaction data
│   │   ├── routers/        # FastAPI endpoint handlers
│   │   └── services/       # ML recommender, NLP, & Spotify services
│   ├── tests/              # Pytest automated test suite
│   └── requirements.txt
├── frontend/
│   ├── lib/
│   │   ├── models/         # Data models
│   │   ├── providers/      # State management (Provider)
│   │   ├── services/       # API, location, and sensor services
│   │   ├── views/          # Application screens
│   │   └── widgets/        # Reusable UI components
│   └── pubspec.yaml
├── DEMO.md                 # Live demonstration walkthrough script
└── README.md
```

---

## 📝 License

Distributed under the MIT License. See `LICENSE` for details.
