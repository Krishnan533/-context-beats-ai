import requests
from app.config import settings
from app.services.cache_service import weather_cache
from app.services.weather_mappings import get_weather_mood_tags
from typing import Dict, Any, Optional

class WeatherService:
    @staticmethod
    def get_weather(lat: Optional[float], lon: Optional[float]) -> Dict[str, Any]:
        """
        Fetches live weather from OpenWeather API with a 10-minute cache per lat/lon location.
        Returns temperature, condition, humidity, city, and mood_tags.
        """
        effective_lat = lat if lat is not None else 12.9716  # Bengaluru default
        effective_lon = lon if lon is not None else 77.5946

        # 1. Check 10-minute cache first
        cached = weather_cache.get(effective_lat, effective_lon)
        if cached:
            cached_copy = dict(cached)
            cached_copy["cache_hit"] = True
            return cached_copy

        # 2. Fetch live OpenWeather API
        if settings.OPENWEATHER_API_KEY:
            try:
                url = f"https://api.openweathermap.org/data/2.5/weather?lat={effective_lat}&lon={effective_lon}&appid={settings.OPENWEATHER_API_KEY}&units=metric"
                res = requests.get(url, timeout=4)
                if res.status_code == 200:
                    data = res.json()
                    main_weather = data.get("weather", [{}])[0].get("main", "Clear").lower()
                    description = data.get("weather", [{}])[0].get("description", "clear sky")
                    temp = float(data.get("main", {}).get("temp", 24.0))
                    humidity = int(data.get("main", {}).get("humidity", 55))
                    city = data.get("name", "Current Location")

                    weather_tag = "sunny"
                    if "rain" in main_weather or "drizzle" in main_weather or "thunderstorm" in main_weather:
                        weather_tag = "rainy"
                    elif "cloud" in main_weather or "mist" in main_weather or "haze" in main_weather:
                        weather_tag = "cloudy"
                    elif "snow" in main_weather:
                        weather_tag = "snowy"
                    elif "clear" in main_weather:
                        weather_tag = "clear"

                    mood_tags = get_weather_mood_tags(main_weather, temp)

                    weather_result = {
                        "weather": weather_tag,
                        "temperature": temp,
                        "condition": main_weather,
                        "description": description,
                        "humidity": humidity,
                        "city": city,
                        "mood_tags": mood_tags,
                        "source": "OpenWeather API",
                        "cache_hit": False
                    }

                    # Store in 10-minute cache
                    weather_cache.set(effective_lat, effective_lon, weather_result)
                    return weather_result
            except Exception as e:
                print(f"[WeatherService] API error: {e}. Falling back to default.")

        # Fallback simulation
        mood_tags = get_weather_mood_tags("clear", 24.0)
        fallback_result = {
            "weather": "clear",
            "temperature": 24.0,
            "condition": "clear",
            "description": "clear sky (simulated)",
            "humidity": 60,
            "city": "Bengaluru",
            "mood_tags": mood_tags,
            "source": "Simulated/Fallback",
            "cache_hit": False
        }
        weather_cache.set(effective_lat, effective_lon, fallback_result)
        return fallback_result
