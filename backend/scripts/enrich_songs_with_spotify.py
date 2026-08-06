import os
import sys
import json

# Add backend root to Python path
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from app.services.spotify_service import spotify_service

def enrich_dataset():
    data_path = os.path.join(os.path.dirname(__file__), "..", "app", "data", "songs_dataset.json")
    if not os.path.exists(data_path):
        print(f"[Enrichment] Dataset file not found at {data_path}")
        return

    with open(data_path, "r", encoding="utf-8") as f:
        songs = json.load(f)

    print(f"[Enrichment] Processing {len(songs)} tracks with Spotify Service...")
    has_credentials = spotify_service.get_access_token() is not None

    if not has_credentials:
        print("[Enrichment] Spotify Client ID/Secret not set in .env! Using offline metadata enrichment fallback.")

    enriched_count = 0
    preview_count = 0

    for song in songs:
        title = song.get("title", "")
        artist = song.get("artist", "")

        # Default external url fallback
        if "external_spotify_url" not in song:
            song["external_spotify_url"] = f"https://open.spotify.com/search/{title.replace(' ', '%20')}"

        if has_credentials:
            result = spotify_service.search_track(title, artist)
            if result:
                song["spotify_track_id"] = result.get("spotify_track_id")
                
                # Spotify preview_url (can be null for some licensed tracks)
                if result.get("preview_url"):
                    song["preview_url"] = result["preview_url"]
                    preview_count += 1
                
                if result.get("album_art_url"):
                    song["cover_art"] = result["album_art_url"]
                    song["album_art_url"] = result["album_art_url"]
                
                if result.get("external_spotify_url"):
                    song["external_spotify_url"] = result["external_spotify_url"]
                
                enriched_count += 1
                print(f"  ✓ Enriched '{title}' by {artist} -> ID: {song.get('spotify_track_id')}")
            else:
                print(f"  - Spotify search returned no match for '{title}'")
        else:
            # Fallback when no Spotify keys are provided yet
            if "album_art_url" not in song:
                song["album_art_url"] = song.get("cover_art")
            if song.get("preview_url"):
                preview_count += 1

    with open(data_path, "w", encoding="utf-8") as f:
        json.dump(songs, f, indent=2)

    print("\n=======================================================")
    print(f"[Enrichment Complete] Total Songs: {len(songs)}")
    print(f"Enriched via Spotify API: {enriched_count}")
    print(f"Songs with Active Preview URL: {preview_count}")
    print("=======================================================\n")

if __name__ == "__main__":
    enrich_dataset()
