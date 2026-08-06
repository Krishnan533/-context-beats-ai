from fastapi import APIRouter, HTTPException, Query
from pydantic import BaseModel, Field
from typing import Optional, Dict, Any, List
import datetime

from app.services.weather_service import WeatherService
from app.services.nlp_service import NLPService
from app.services.firebase_service import firebase_service

router = APIRouter(prefix="/api/context", tags=["Context Intelligence"])

class ActivityPayload(BaseModel):
    user_id: str = "demo_user"
    activity: str = Field(..., description="Detected activity: 'stationary', 'walking', 'running', 'driving'")
    speed_kmh: Optional[float] = 0.0
    accelerometer_std: Optional[float] = 0.0
    timestamp: Optional[str] = None

class MoodPayload(BaseModel):
    user_id: str = "demo_user"
    text: str
    timestamp: Optional[str] = None

class AggregateContextPayload(BaseModel):
    user_id: str = "demo_user"
    weather: Optional[str] = "clear"
    temperature: Optional[float] = 24.0
    humidity: Optional[int] = 50
    time_of_day: Optional[str] = "evening"
    activity: Optional[str] = "stationary"
    mood: Optional[str] = "neutral"
    mood_text: Optional[str] = None
    location_type: Optional[str] = "outdoor"  # 'home', 'college', 'gym', 'outdoor'
    latitude: Optional[float] = None
    longitude: Optional[float] = None

@router.get("/weather")
def get_live_weather(lat: Optional[float] = Query(None), lon: Optional[float] = Query(None)):
    """
    Returns temperature, condition, humidity, city, and mapped mood tags with a 10-minute cache per location.
    """
    result = WeatherService.get_weather(lat, lon)
    return {
        "status": "success",
        "weather_data": result
    }

@router.post("/activity")
def report_activity(payload: ActivityPayload):
    """
    Logs activity state changes and raw sensor data to Firestore for ML training.
    """
    ts = payload.timestamp or datetime.datetime.utcnow().isoformat()

    # Log to Firestore 'raw_sensor_samples' collection
    firebase_service.log_event(
        user_id=payload.user_id,
        event_type="raw_sensor_sample",
        data={
            "activity": payload.activity,
            "speed_kmh": payload.speed_kmh,
            "accelerometer_std": payload.accelerometer_std,
            "timestamp": ts
        }
    )

    return {
        "status": "success",
        "message": f"Activity '{payload.activity}' logged for user '{payload.user_id}'",
        "activity": payload.activity,
        "speed_kmh": payload.speed_kmh
    }

@router.post("/mood")
def submit_mood(payload: MoodPayload):
    """
    Classifies mood text into happy/sad/stressed/neutral/excited using VADER NLP
    and logs snapshot to Firestore context_history.
    """
    nlp_result = NLPService.classify_mood_text(payload.text)
    ts = payload.timestamp or datetime.datetime.utcnow().isoformat()

    # Log mood event to Firestore
    firebase_service.log_event(
        user_id=payload.user_id,
        event_type="user_mood_input",
        data={
            "text": payload.text,
            "classified_mood": nlp_result["mood"],
            "compound_score": nlp_result["compound_score"],
            "timestamp": ts
        }
    )

    return {
        "status": "success",
        "user_id": payload.user_id,
        "input_text": payload.text,
        "classified_mood": nlp_result["mood"],
        "analysis": nlp_result
    }

@router.post("/aggregate")
def aggregate_context(payload: AggregateContextPayload):
    """
    Combines weather, time, activity, mood, and geofenced location_type into a single snapshot
    and logs it in Firestore 'context_history' for collaborative filtering & ML training.
    """
    ts = datetime.datetime.utcnow().isoformat()

    snapshot = {
        "user_id": payload.user_id,
        "weather": payload.weather,
        "temperature": payload.temperature,
        "humidity": payload.humidity,
        "time_of_day": payload.time_of_day,
        "activity": payload.activity,
        "mood": payload.mood,
        "location_type": payload.location_type,
        "latitude": payload.latitude,
        "longitude": payload.longitude,
        "timestamp": ts
    }

    # Store snapshot in Firestore 'context_history'
    firebase_service.log_event(
        user_id=payload.user_id,
        event_type="context_history_snapshot",
        data=snapshot
    )

    return {
        "status": "success",
        "message": "Unified context snapshot aggregated successfully",
        "snapshot": snapshot
    }
