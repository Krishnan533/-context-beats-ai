import json
import os
import random

def generate_synthetic_data(song_dataset_path: str, output_path: str, num_samples: int = 750):
    if not os.path.exists(song_dataset_path):
        return []

    with open(song_dataset_path, "r", encoding="utf-8") as f:
        songs = json.load(f)

    if not songs:
        return []

    user_ids = [f"user_{i:03d}" for i in range(1, 31)]  # 30 synthetic users
    weathers = ["clear", "rainy", "sunny", "cloudy", "snowy"]
    times = ["morning", "afternoon", "evening", "night"]
    activities = ["stationary", "running", "walking", "driving", "workout", "studying"]
    moods = ["happy", "sad", "stressed", "neutral", "excited", "chill"]
    locations = ["home", "college", "gym", "outdoor"]

    samples = []

    for i in range(num_samples):
        user_id = random.choice(user_ids)
        weather = random.choice(weathers)
        time_of_day = random.choice(times)
        activity = random.choice(activities)
        mood = random.choice(moods)
        location_type = random.choice(locations)

        # Match song logically to generate realistic preferences
        candidate_songs = []
        for s in songs:
            tags = s.get("tags", {})
            score = 0
            if weather in tags.get("weather", []):
                score += 2
            if time_of_day in tags.get("time_of_day", []):
                score += 2
            if activity in tags.get("activity", []):
                score += 3
            if mood in tags.get("mood", []):
                score += 3
            candidate_songs.append((s, score))

        candidate_songs.sort(key=lambda x: x[1], reverse=True)
        top_picks = candidate_songs[:4]

        selected_song, fit_score = random.choice(top_picks if top_picks else [(random.choice(songs), 0)])

        # Label: 0 = skipped, 1 = completed/played, 2 = liked
        if fit_score >= 5:
            action = random.choice(["like", "repeat", "like"])
            label = 2
        elif fit_score >= 2:
            action = "play"
            label = 1
        else:
            action = "skip"
            label = 0

        samples.append({
            "event_id": f"evt_{i+1:04d}",
            "user_id": user_id,
            "song_id": selected_song["id"],
            "genre": selected_song.get("genre", "Pop"),
            "context": {
                "weather": weather,
                "time_of_day": time_of_day,
                "activity": activity,
                "mood": mood,
                "location_type": location_type,
            },
            "action": action,
            "engagement_label": label,  # 0=skip, 1=play, 2=like
            "synthetic": True
        })

    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(samples, f, indent=2)

    return samples

if __name__ == "__main__":
    base_dir = os.path.dirname(__file__)
    dataset_p = os.path.join(base_dir, "..", "data", "songs_dataset.json")
    output_p = os.path.join(base_dir, "..", "data", "synthetic_interactions.json")
    gen = generate_synthetic_data(dataset_p, output_p, 750)
    print(f"[SyntheticGenerator] Generated {len(gen)} seed interaction samples.")
