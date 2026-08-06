import time
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_content_based_ranking_scenarios():
    scenarios = [
        ("rainy", "evening", "stationary", "chill", "Rainy Evening Chill"),
        ("sunny", "afternoon", "running", "energetic", "Sunny Running Sprint"),
        ("cloudy", "evening", "studying", "focused", "College Exam Focus"),
    ]

    for weather, time_of_day, activity, mood, label in scenarios:
        start_t = time.time()
        res = client.post("/api/recommend", json={
            "weather": weather,
            "time_of_day": time_of_day,
            "activity": activity,
            "mood": mood,
            "user_id": "new_cold_start_user"
        })
        elapsed = time.time() - start_t

        assert res.status_code == 200, f"Failed for scenario {label}"
        data = res.json()
        assert data["status"] == "success"
        assert len(data["recommendations"]) > 0
        assert elapsed < 1.0, f"Latency too high: {elapsed:.3f}s for {label}"

        first_song = data["recommendations"][0]
        assert "match_score" in first_song
        assert first_song["match_score"] >= 50

def test_cold_start_user_fallback():
    res = client.post("/api/recommend", json={
        "weather": "clear",
        "user_id": "brand_new_user_9999"
    })
    assert res.status_code == 200
    data = res.json()
    assert data["is_cold_start"] is True
    assert data["alpha_content_weight"] == 1.0

def test_hybrid_score_combination_latency():
    start_t = time.time()
    res = client.post("/api/recommend", json={
        "weather": "rainy",
        "activity": "walking",
        "user_id": "user_001"  # Existing synthetic user with 20+ events
    })
    elapsed = time.time() - start_t

    assert res.status_code == 200
    data = res.json()
    assert data["is_cold_start"] is False
    assert elapsed < 1.0
    assert "recommendations" in data

def test_model_retrain_endpoint():
    res = client.post("/api/model/retrain", json={
        "alpha_content_weight": 0.65,
        "generate_fresh_synthetic": False
    })
    assert res.status_code == 200
    data = res.json()
    assert data["status"] == "success"
    assert data["model_status"]["is_trained"] is True
    assert data["model_status"]["alpha_content_weight"] == 0.65

def test_model_status_endpoint():
    res = client.get("/api/model/status")
    assert res.status_code == 200
    data = res.json()
    assert data["status"] == "success"
    assert data["metrics"]["total_songs_in_catalog"] > 0
