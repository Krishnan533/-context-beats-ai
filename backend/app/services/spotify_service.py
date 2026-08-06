import os
import sys
import time
import base64
import json
import urllib.request
import urllib.parse
from typing import Optional, Dict, Any

# Load .env file if available
try:
    from dotenv import load_dotenv
    env_path = os.path.join(os.path.dirname(__file__), "..", "..", ".env")
    load_dotenv(dotenv_path=env_path)
except ImportError:
    pass

class SpotifyService:
    def __init__(self):
        self.client_id = os.getenv("SPOTIFY_CLIENT_ID", "")
        self.client_secret = os.getenv("SPOTIFY_CLIENT_SECRET", "")
        self._access_token: Optional[str] = None
        self._token_expires_at: float = 0.0

    def get_access_token(self) -> Optional[str]:
        """
        Retrieves access token using Client Credentials Flow.
        Caches token until expiration (3600s).
        """
        self.client_id = os.getenv("SPOTIFY_CLIENT_ID", self.client_id)
        self.client_secret = os.getenv("SPOTIFY_CLIENT_SECRET", self.client_secret)

        if not self.client_id or not self.client_secret:
            return None

        # Return cached token if still valid
        if self._access_token and time.time() < self._token_expires_at - 60:
            return self._access_token

        try:
            auth_header = base64.b64encode(f"{self.client_id}:{self.client_secret}".encode()).decode()
            token_url = "https://accounts.spotify.com/api/token"
            data = urllib.parse.urlencode({"grant_type": "client_credentials"}).encode("utf-8")

            req = urllib.request.Request(
                token_url,
                data=data,
                headers={
                    "Authorization": f"Basic {auth_header}",
                    "Content-Type": "application/x-www-form-urlencoded"
                }
            )

            with urllib.request.urlopen(req, timeout=5) as response:
                if response.status == 200:
                    res_body = json.loads(response.read().decode("utf-8"))
                    self._access_token = res_body.get("access_token")
                    expires_in = res_body.get("expires_in", 3600)
                    self._token_expires_at = time.time() + expires_in
                    return self._access_token
        except Exception as e:
            print(f"[SpotifyService] Auth token error: {e}", file=sys.stderr)

        return None

    def search_track(self, title: str, artist: str) -> Optional[Dict[str, Any]]:
        """
        Searches Spotify for track by title and artist name.
        Returns spotify_track_id, preview_url, album_art_url, external_spotify_url.
        """
        token = self.get_access_token()
        if not token:
            return None

        query = f"{title} {artist}"
        encoded_q = urllib.parse.quote(query)
        search_url = f"https://api.spotify.com/v1/search?q={encoded_q}&type=track&limit=1"

        try:
            req = urllib.request.Request(
                search_url,
                headers={"Authorization": f"Bearer {token}"}
            )

            with urllib.request.urlopen(req, timeout=5) as response:
                if response.status == 200:
                    data = json.loads(response.read().decode("utf-8"))
                    items = data.get("tracks", {}).get("items", [])
                    if items:
                        track = items[0]
                        images = track.get("album", {}).get("images", [])
                        album_art = images[0]["url"] if images else None
                        
                        return {
                            "spotify_track_id": track.get("id"),
                            "preview_url": track.get("preview_url"), # 30-sec MP3 clip or None
                            "album_art_url": album_art,
                            "external_spotify_url": track.get("external_urls", {}).get("spotify")
                        }
        except Exception as e:
            print(f"[SpotifyService] Track search error for '{query}': {e}", file=sys.stderr)

        return None

spotify_service = SpotifyService()
