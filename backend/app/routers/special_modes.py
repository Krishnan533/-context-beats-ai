from fastapi import APIRouter
from app.services.special_modes_resolver import resolve_active_mode

router = APIRouter(prefix="/api/special-modes", tags=["Special Context Modes"])

@router.get("/detect")
def detect_special_modes(
    speed_kmh: float = 0.0,
    stress_input: bool = False,
    weather: str = "clear",
    mood: str = "neutral",
    voice_command: str = "",
    lat: float = None,
    lon: float = None
):
    """
    Evaluates current system date and sensor data to resolve the single winning active mode
    in priority order: Emergency > Voice > Travel > Festival > Normal.
    """
    ctx = {
        "weather": weather,
        "mood": "stressed" if stress_input else mood,
        "speed_kmh": speed_kmh,
        "voice_command": voice_command,
        "latitude": lat,
        "longitude": lon
    }

    biased_context, active_mode = resolve_active_mode(ctx)

    return {
        "status": "success",
        "active_mode": active_mode,
        "biased_context": biased_context
    }
