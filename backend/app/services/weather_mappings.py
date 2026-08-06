# Mappings from OpenWeather condition codes & temperatures to mood tags

WEATHER_MOOD_MAPPINGS = {
    "rain": ["melancholy", "calm", "chill", "relaxed"],
    "drizzle": ["melancholy", "calm", "chill"],
    "thunderstorm": ["melancholy", "intense", "chill"],
    "clear_hot": ["energetic", "happy", "upbeat"],     # Temp > 28°C
    "clear_mild": ["happy", "chill", "relaxed"],      # 18°C - 28°C
    "clear_cool": ["chill", "focused", "cozy"],       # Temp < 18°C
    "clouds": ["chill", "focused", "melancholy"],
    "mist": ["chill", "focused", "melancholy"],
    "haze": ["chill", "focused"],
    "snow": ["cozy", "peaceful", "chill"],
}

def get_weather_mood_tags(condition: str, temp_celsius: float) -> list:
    cond_lower = condition.lower()
    if "rain" in cond_lower:
        return WEATHER_MOOD_MAPPINGS["rain"]
    elif "drizzle" in cond_lower:
        return WEATHER_MOOD_MAPPINGS["drizzle"]
    elif "thunderstorm" in cond_lower:
        return WEATHER_MOOD_MAPPINGS["thunderstorm"]
    elif "snow" in cond_lower:
        return WEATHER_MOOD_MAPPINGS["snow"]
    elif "cloud" in cond_lower:
        return WEATHER_MOOD_MAPPINGS["clouds"]
    elif "clear" in cond_lower:
        if temp_celsius > 28.0:
            return WEATHER_MOOD_MAPPINGS["clear_hot"]
        elif temp_celsius < 18.0:
            return WEATHER_MOOD_MAPPINGS["clear_cool"]
        else:
            return WEATHER_MOOD_MAPPINGS["clear_mild"]
    else:
        return ["chill", "focused"]
