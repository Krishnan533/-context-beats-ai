from fastapi import APIRouter, HTTPException, Query
from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any
import os

from app.services.ml_recommender import HybridEngineV3
from app.services.weather_service import WeatherService
from app.services.nlp_service import NLPService
from app.services.firebase_service import firebase_service
from app.services.special_modes_resolver import resolve_active_mode

router = APIRouter(prefix="/api", tags=["Recommendation Engine"])

DATASET_PATH = os.path.join(os.path.dirname(__file__), "..", "data", "songs_dataset.json")
SYNTHETIC_PATH = os.path.join(os.path.dirname(__file__), "..", "data", "synthetic_interactions.json")

ml_engine = HybridEngineV3(dataset_path=DATASET_PATH, synthetic_path=SYNTHETIC_PATH, alpha_content=0.6)

class RecommendRequest(BaseModel):
    weather: Optional[str] = "clear"
    time_of_day: Optional[str] = "evening"
    activity: Optional[str] = "stationary"
    mood: Optional[str] = "chill"
    mood_text: Optional[str] = None
    voice_command: Optional[str] = None
    speed_kmh: Optional[float] = 0.0
    location_type: Optional[str] = "home"
    user_id: Optional[str] = "guest_user"
    latitude: Optional[float] = None
    longitude: Optional[float] = None

class FeedbackRequest(BaseModel):
    user_id: str = "guest_user"
    song_id: str
    action: str = Field(..., description="Action type: 'like', 'skip', or 'repeat'")
    play_duration_seconds: Optional[float] = 0.0

class MoodAnalyzeRequest(BaseModel):
    text: str

@router.post("/recommend")
def get_recommendations(req: RecommendRequest):
    # 1. Fetch live weather fallback if lat/lon provided
    live_weather_info = WeatherService.get_weather(req.latitude, req.longitude)
    effective_weather = req.weather if req.weather else live_weather_info["weather"]

    # 2. Process NLP text mood if provided
    target_energy = 0.5
    effective_mood = req.mood
    nlp_data = {}
    if req.mood_text and req.mood_text.strip():
        nlp_res = NLPService.analyze_mood_text(req.mood_text)
        nlp_data = nlp_res
        if nlp_res.get("detected_moods"):
            effective_mood = nlp_res["detected_moods"][0]
        target_energy = nlp_res.get("target_energy", 0.5)

    # 3. Resolve active mode in strict priority order (Emergency > Voice > Travel > Festival > Normal)
    raw_context = {
        "weather": effective_weather,
        "time_of_day": req.time_of_day,
        "activity": req.activity,
        "mood": effective_mood,
        "voice_command": req.voice_command,
        "speed_kmh": req.speed_kmh,
        "latitude": req.latitude,
        "longitude": req.longitude,
        "target_energy": target_energy
    }

    biased_context, active_mode = resolve_active_mode(raw_context)

    # 4. Generate recommendations via ML Hybrid Engine
    res_dict = ml_engine.recommend(
        weather=biased_context.get("weather", "clear"),
        time_of_day=biased_context.get("time_of_day", "evening"),
        activity=biased_context.get("activity", "stationary"),
        mood=biased_context.get("mood", "chill"),
        user_id=req.user_id or "guest_user",
        top_n=10,
        target_energy=biased_context.get("target_energy", target_energy)
    )

    recommendations = res_dict["songs"]

    # 5. Log telemetry to Firestore
    firebase_service.log_event(
        user_id=req.user_id or "guest_user",
        event_type="ml_recommendation_served",
        data={
            "weather": biased_context.get("weather"),
            "activity": biased_context.get("activity"),
            "mood": biased_context.get("mood"),
            "active_mode": active_mode["mode_key"],
            "top_song": recommendations[0]["id"] if recommendations else None
        }
    )

    return {
        "status": "success",
        "engine": "Scikit-Learn Hybrid Recommender V3",
        "active_mode": active_mode,
        "is_cold_start": res_dict["is_cold_start"],
        "alpha_content_weight": res_dict["alpha_content_weight"],
        "context_summary": {
            "weather": biased_context.get("weather"),
            "time_of_day": req.time_of_day,
            "activity": biased_context.get("activity"),
            "mood": biased_context.get("mood"),
            "location_type": req.location_type,
            "voice_command": req.voice_command,
            "weather_details": live_weather_info,
            "nlp_analysis": nlp_data
        },
        "count": len(recommendations),
        "recommendations": recommendations
    }

@router.post("/feedback")
def submit_feedback(req: FeedbackRequest):
    if req.action not in ["like", "skip", "repeat"]:
        raise HTTPException(status_code=400, detail="Invalid action type. Must be 'like', 'skip', or 'repeat'.")

    ml_engine.record_feedback(user_id=req.user_id, song_id=req.song_id, action=req.action)

    firebase_service.log_event(
        user_id=req.user_id,
        event_type="song_feedback",
        data={
            "song_id": req.song_id,
            "action": req.action,
            "play_duration_seconds": req.play_duration_seconds
        }
    )

    return {
        "status": "success",
        "message": f"Feedback '{req.action}' recorded for song '{req.song_id}'.",
        "updated_weight": ml_engine.user_feedback.get(req.user_id, {}).get(req.song_id, 1.0)
    }

@router.post("/mood/analyze")
def analyze_mood(req: MoodAnalyzeRequest):
    result = NLPService.analyze_mood_text(req.text)
    return {"status": "success", "result": result}

@router.get("/songs")
def list_all_songs():
    return {"status": "success", "count": len(ml_engine.songs), "songs": ml_engine.songs}
