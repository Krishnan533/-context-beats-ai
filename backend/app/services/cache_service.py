import time
from typing import Dict, Any, Optional

class WeatherCache:
    def __init__(self, ttl_seconds: int = 600):  # 10 minutes default
        self.ttl_seconds = ttl_seconds
        self._cache: Dict[str, Dict[str, Any]] = {}

    def _make_key(self, lat: float, lon: float) -> str:
        # Round coordinates to ~1km grid (2 decimal places) for caching
        grid_lat = round(lat, 2)
        grid_lon = round(lon, 2)
        return f"{grid_lat}:{grid_lon}"

    def get(self, lat: float, lon: float) -> Optional[Dict[str, Any]]:
        key = self._make_key(lat, lon)
        entry = self._cache.get(key)
        if not entry:
            return None
        
        # Check TTL
        if time.time() - entry["timestamp"] > self.ttl_seconds:
            del self._cache[key]
            return None
            
        return entry["data"]

    def set(self, lat: float, lon: float, data: Dict[str, Any]):
        key = self._make_key(lat, lon)
        self._cache[key] = {
            "timestamp": time.time(),
            "data": data
        }

    def clear(self):
        self._cache.clear()

weather_cache = WeatherCache(ttl_seconds=600)
