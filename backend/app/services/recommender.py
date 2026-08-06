import json
import os
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity
from typing import List, Dict, Any

class HybridRecommender:
    def __init__(self, dataset_path: str):
        self.dataset_path = dataset_path
        self.songs: List[Dict[str, Any]] = []
        self.user_feedback: Dict[str, Dict[str, float]] = {}  # user_id -> {song_id: multiplier}
        self.load_dataset()

    def load_dataset(self):
        if os.path.exists(self.dataset_path):
            with open(self.dataset_path, "r", encoding="utf-8") as f:
                self.songs = json.load(f)
        else:
            self.songs = []

    def record_feedback(self, user_id: str, song_id: str, action: str):
        """
        Action can be 'like' (+0.3 multiplier), 'skip' (-0.4 multiplier), or 'repeat' (+0.5 multiplier).
        """
        if user_id not in self.user_feedback:
            self.user_feedback[user_id] = {}
        
        current = self.user_feedback[user_id].get(song_id, 1.0)
        if action == "like":
            self.user_feedback[user_id][song_id] = min(current + 0.35, 2.0)
        elif action == "skip":
            self.user_feedback[user_id][song_id] = max(current - 0.45, 0.1)
        elif action == "repeat":
            self.user_feedback[user_id][song_id] = min(current + 0.50, 2.2)

    def _build_song_doc(self, song: Dict[str, Any]) -> str:
        tags = song.get("tags", {})
        weather_str = " ".join(tags.get("weather", []))
        time_str = " ".join(tags.get("time_of_day", []))
        activity_str = " ".join(tags.get("activity", []))
        mood_str = " ".join(tags.get("mood", []))
        genre = song.get("genre", "")
        return f"{genre} {weather_str} {time_str} {activity_str} {mood_str}"

    def recommend(
        self,
        weather: str,
        time_of_day: str,
        activity: str,
        mood: str,
        user_id: str = "guest",
        top_n: int = 10,
        target_energy: float = 0.5
    ) -> List[Dict[str, Any]]:
        if not self.songs:
            return []

        # 1. Build context query document
        query_doc = f"{weather} {time_of_day} {activity} {mood}"

        # 2. Build song corpus
        corpus = [self._build_song_doc(s) for s in self.songs]
        corpus.append(query_doc)

        # 3. Vectorize via TF-IDF
        vectorizer = TfidfVectorizer(token_pattern=r"(?u)\b\w+\b")
        tfidf_matrix = vectorizer.fit_transform(corpus)

        # Query vector is the last row
        song_vectors = tfidf_matrix[:-1]
        query_vector = tfidf_matrix[-1]

        # 4. Compute Cosine Similarity
        raw_similarities = cosine_similarity(query_vector, song_vectors).flatten()

        # 5. Score calculation with Energy proximity & User feedback weighting
        user_weights = self.user_feedback.get(user_id, {})
        results = []

        for idx, song in enumerate(self.songs):
            base_sim = float(raw_similarities[idx])
            
            # Energy match delta penalty (e.g. if running, high energy gets boost)
            song_energy = song.get("energy", 0.5)
            energy_diff = abs(song_energy - target_energy)
            energy_score = 1.0 - (energy_diff * 0.4)

            # Combine similarity with energy proximity
            combined_score = (base_sim * 0.70) + (energy_score * 0.30)
            
            # Apply user feedback multiplier
            feedback_mult = user_weights.get(song["id"], 1.0)
            final_score = combined_score * feedback_mult

            # Convert to match percentage (between 50% and 99%)
            match_pct = int(min(max(final_score * 100, 52), 99))

            # Build match explanation reason
            reasons = []
            tags = song.get("tags", {})
            if weather in tags.get("weather", []):
                reasons.append(f"Fits {weather.capitalize()} Weather")
            if time_of_day in tags.get("time_of_day", []):
                reasons.append(f"Ideal for {time_of_day.capitalize()}")
            if activity in tags.get("activity", []):
                reasons.append(f"Matches {activity.capitalize()}")
            if mood in tags.get("mood", []):
                reasons.append(f"Matches {mood.capitalize()} Mood")
            
            if not reasons:
                reasons.append(f"Recommended for your current vibe")

            song_copy = dict(song)
            song_copy["match_score"] = match_pct
            song_copy["context_reasons"] = reasons
            song_copy["feedback_multiplier"] = round(feedback_mult, 2)
            results.append(song_copy)

        # Sort by final score descending
        results.sort(key=lambda x: x["match_score"], reverse=True)
        return results[:top_n]
