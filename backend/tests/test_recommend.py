from fastapi.testclient import TestClient
from app.main import app
from app.services.nlp_service import NLPService
from app.services.recommender import HybridRecommender
import os

client = TestClient(app)

def test_root_endpoint():
    res = client.get("/")
    assert res.status_code == 200
    assert res.json()["status"] == "healthy"

def test_recommend_endpoint():
    payload = {
        "weather": "rainy",
        "time_of_day": "evening",
        "activity": "stationary",
        "mood": "chill",
        "mood_text": "tired after work with coffee",
        "user_id": "test_user"
    }
    res = client.post("/api/recommend", json=payload)
    assert res.status_code == 200
    data = res.json()
    assert data["status"] == "success"
    assert len(data["recommendations"]) > 0
    first_song = data["recommendations"][0]
    assert "id" in first_song
    assert "match_score" in first_song
    assert first_song["match_score"] >= 50

def test_feedback_endpoint():
    payload = {
        "user_id": "test_user",
        "song_id": "song_001",
        "action": "like"
    }
    res = client.post("/api/feedback", json=payload)
    assert res.status_code == 200
    assert res.json()["status"] == "success"

def test_nlp_service():
    res = NLPService.analyze_mood_text("heavy running workout session at gym")
    assert "energetic" in res["detected_moods"] or res["target_energy"] > 0.6

def test_special_modes():
    res = client.get("/api/special-modes/detect?speed_kmh=45.0&weather=rainy")
    assert res.status_code == 200
    data = res.json()
    assert "active_mode" in data
    assert data["active_mode"]["mode_key"] == "emergency_relax"
