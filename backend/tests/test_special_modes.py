import datetime
from fastapi.testclient import TestClient
from app.main import app
from app.services.special_modes_resolver import resolve_active_mode

client = TestClient(app)

def test_festival_mode_date_detection():
    diwali_date = datetime.date(2026, 10, 24)
    ctx = {"weather": "clear", "mood": "neutral", "activity": "stationary"}
    biased_ctx, mode = resolve_active_mode(ctx, date_override=diwali_date)
    assert mode["mode_key"] == "festival"
    assert "Diwali" in mode["title"]

def test_travel_mode_geofence_detection():
    # Bengaluru Airport coordinates
    ctx = {"weather": "clear", "latitude": 13.1986, "longitude": 77.7066}
    biased_ctx, mode = resolve_active_mode(ctx)
    assert mode["mode_key"] == "travel"
    assert "Travel Mode" in mode["title"]

def test_emergency_relax_mode_detection():
    ctx = {"weather": "thunderstorm", "mood": "stressed"}
    biased_ctx, mode = resolve_active_mode(ctx)
    assert mode["mode_key"] == "emergency_relax"
    assert mode["priority"] == 1
    assert biased_ctx["mood"] == "chill"

def test_voice_command_shortcuts():
    scenarios = [
        ("I'm sleepy", "stationary", "chill"),
        ("I'm studying for exam", "studying", "focused"),
        ("I'm driving on highway", "driving", "energetic"),
    ]

    for phrase, exp_act, exp_mood in scenarios:
        ctx = {"voice_command": phrase, "weather": "clear"}
        biased_ctx, mode = resolve_active_mode(ctx)
        assert mode["mode_key"] == "voice_shortcut"
        assert biased_ctx["activity"] == exp_act
        assert biased_ctx["mood"] == exp_mood

def test_strict_priority_resolution():
    """
    CRITICAL TEST: When Heavy Rain (Emergency, priority 1) AND Diwali date (Festival, priority 4)
    occur simultaneously, Emergency Mode MUST win!
    """
    diwali_date = datetime.date(2026, 10, 24)
    ctx = {
        "weather": "thunderstorm",
        "mood": "stressed",
        "voice_command": "I'm studying",
        "speed_kmh": 45.0
    }

    biased_ctx, winning_mode = resolve_active_mode(ctx, date_override=diwali_date)
    assert winning_mode["mode_key"] == "emergency_relax"
    assert winning_mode["priority"] == 1, "Emergency mode failed to override lower priority modes"

def test_special_modes_detect_endpoint():
    res = client.get("/api/special-modes/detect?weather=thunderstorm&stress_input=true")
    assert res.status_code == 200
    data = res.json()
    assert data["status"] == "success"
    assert data["active_mode"]["mode_key"] == "emergency_relax"
