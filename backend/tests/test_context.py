from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_weather_caching_endpoint():
    # First call - cache miss
    res1 = client.get("/api/context/weather?lat=12.97&lon=77.59")
    assert res1.status_code == 200
    data1 = res1.json()["weather_data"]
    assert "temperature" in data1
    assert "humidity" in data1
    assert "mood_tags" in data1

    # Second call - cache hit!
    res2 = client.get("/api/context/weather?lat=12.97&lon=77.59")
    assert res2.status_code == 200
    data2 = res2.json()["weather_data"]
    assert data2["cache_hit"] is True

def test_mood_nlp_classification():
    samples = [
        ("can't wait for the workout session!", "excited"),
        ("so stressed and overwhelmed by exam deadlines", "stressed"),
        ("feeling sad and lonely", "sad"),
        ("it is a happy and cheerful day", "happy"),
        ("reading a book quietly", "neutral"),
    ]

    for sentence, expected_mood in samples:
        res = client.post("/api/context/mood", json={"user_id": "test_user", "text": sentence})
        assert res.status_code == 200
        classified = res.json()["classified_mood"]
        assert classified == expected_mood, f"Expected '{expected_mood}' for text '{sentence}', got '{classified}'"

def test_activity_logging_endpoint():
    res = client.post("/api/context/activity", json={
        "user_id": "test_user",
        "activity": "running",
        "speed_kmh": 12.5,
        "accelerometer_std": 2.4
    })
    assert res.status_code == 200
    assert res.json()["status"] == "success"
    assert res.json()["activity"] == "running"

def test_aggregate_context_endpoint():
    payload = {
        "user_id": "test_user",
        "weather": "rainy",
        "temperature": 21.0,
        "humidity": 85,
        "time_of_day": "evening",
        "activity": "walking",
        "mood": "calm",
        "location_type": "home"
    }
    res = client.post("/api/context/aggregate", json=payload)
    assert res.status_code == 200
    assert res.json()["status"] == "success"
    assert res.json()["snapshot"]["location_type"] == "home"
