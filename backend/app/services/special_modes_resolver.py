import json
import os
import datetime
from typing import Dict, Any, Tuple

# Travel Geofences (Bengaluru International Airport & City Railway Station)
TRAVEL_GEOFENCES = [
    {"name": "Bengaluru Airport Terminal", "lat": 13.1986, "lon": 77.7066, "radius_m": 2000},
    {"name": "City Railway Station Transit", "lat": 12.9781, "lon": 77.5697, "radius_m": 1000},
]

def _haversine_distance(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    import math
    p = 0.017453292519943295
    a = 0.5 - math.cos((lat2 - lat1) * p)/2 + math.cos(lat1 * p) * math.cos(lat2 * p) * (1 - math.cos((lon2 - lon1) * p))/2
    return 12742000 * math.asin(math.sqrt(a))  # distance in meters

def resolve_active_mode(context: Dict[str, Any], date_override: datetime.date = None) -> Tuple[Dict[str, Any], Dict[str, Any]]:
    """
    Evaluates mode triggers in strict priority order:
    1. Emergency / Relax Mode
    2. Voice Command Shortcuts
    3. Travel Mode
    4. Festival Mode
    5. Normal Mode
    
    Returns (biased_context_dict, active_mode_metadata).
    """
    biased_context = dict(context)

    weather = str(context.get("weather", "clear")).lower()
    mood = str(context.get("mood", "neutral")).lower()
    activity = str(context.get("activity", "stationary")).lower()
    voice_cmd = str(context.get("voice_command", "")).lower()
    speed_kmh = float(context.get("speed_kmh", 0.0) or 0.0)
    lat = context.get("latitude")
    lon = context.get("longitude")

    today = date_override if date_override else datetime.date.today()
    month, day = today.month, today.day

    # -------------------------------------------------------------
    # 1. PRIORITY 1: Emergency / Relax Mode
    # -------------------------------------------------------------
    if weather in ["rainy", "thunderstorm", "storm"] or mood in ["stressed", "sad"]:
        biased_context["mood"] = "chill"
        biased_context["target_energy"] = 0.25
        active_mode = {
            "mode_key": "emergency_relax",
            "priority": 1,
            "title": "🌧️ Emergency / Relax Mode Active",
            "banner_text": "Heavy rain or stress detected — soothing calming playlist active.",
            "icon": "🌧️",
            "badge_color": "purple"
        }
        return (biased_context, active_mode)

    # -------------------------------------------------------------
    # 2. PRIORITY 2: Voice Command Shortcuts
    # -------------------------------------------------------------
    if voice_cmd and voice_cmd.strip():
        v_lower = voice_cmd.strip().lower()
        matched_shortcut = None

        if "sleep" in v_lower or "tired" in v_lower:
            matched_shortcut = "sleepy"
            biased_context["activity"] = "stationary"
            biased_context["mood"] = "chill"
            biased_context["target_energy"] = 0.20
        elif "study" in v_lower or "code" in v_lower or "read" in v_lower:
            matched_shortcut = "studying"
            biased_context["activity"] = "studying"
            biased_context["mood"] = "focused"
            biased_context["target_energy"] = 0.40
        elif "driv" in v_lower or "commute" in v_lower or "road" in v_lower:
            matched_shortcut = "driving"
            biased_context["activity"] = "driving"
            biased_context["mood"] = "energetic"
            biased_context["target_energy"] = 0.80

        if matched_shortcut:
            active_mode = {
                "mode_key": "voice_shortcut",
                "priority": 2,
                "title": f"🎙️ Voice Shortcut Active",
                "banner_text": f"Shortcut triggered: '{voice_cmd}'",
                "icon": "🎙️",
                "badge_color": "cyan"
            }
            return (biased_context, active_mode)

    # -------------------------------------------------------------
    # 3. PRIORITY 3: Travel Mode
    # -------------------------------------------------------------
    in_travel_geofence = False
    if lat is not None and lon is not None:
        for g in TRAVEL_GEOFENCES:
            if _haversine_distance(lat, lon, g["lat"], g["lon"]) <= g["radius_m"]:
                in_travel_geofence = True
                break

    if in_travel_geofence or speed_kmh > 25.0 or activity in ["driving", "traveling"]:
        biased_context["activity"] = "driving"
        biased_context["mood"] = "energetic"
        biased_context["target_energy"] = 0.75
        active_mode = {
            "mode_key": "travel",
            "priority": 3,
            "title": "✈️ Travel Mode Active",
            "banner_text": f"Transit detected ({speed_kmh:.0f} km/h) — highway synthwave playlist active.",
            "icon": "✈️",
            "badge_color": "amber"
        }
        return (biased_context, active_mode)

    # -------------------------------------------------------------
    # 4. PRIORITY 4: Festival Mode
    # -------------------------------------------------------------
    calendar_path = os.path.join(os.path.dirname(__file__), "..", "data", "festival_calendar.json")
    if os.path.exists(calendar_path):
        try:
            with open(calendar_path, "r", encoding="utf-8") as f:
                cal_data = json.load(f)
                for fest in cal_data.get("festivals", []):
                    if fest.get("month") == month:
                        r = fest.get("day_range", [1, 31])
                        if r[0] <= day <= r[1]:
                            biased_context["mood"] = "happy"
                            biased_context["target_energy"] = 0.85
                            active_mode = {
                                "mode_key": "festival",
                                "priority": 4,
                                "title": f"{fest.get('icon', '🎉')} {fest.get('name')}",
                                "banner_text": fest.get("banner_text", "Festive playlist active!"),
                                "icon": fest.get("icon", "🎉"),
                                "badge_color": "orange"
                            }
                            return (biased_context, active_mode)
        except Exception as e:
            print(f"[SpecialModesResolver] Festival calendar error: {e}")

    # -------------------------------------------------------------
    # 5. PRIORITY 5: Normal Mode (No Special Override)
    # -------------------------------------------------------------
    active_mode = {
        "mode_key": "normal",
        "priority": 5,
        "title": "⚡ Real-Time AI Sensing",
        "banner_text": "Continuous context-aware music recommendation active.",
        "icon": "⚡",
        "badge_color": "green"
    }
    return (biased_context, active_mode)
