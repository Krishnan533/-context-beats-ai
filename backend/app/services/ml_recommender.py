import json
import os
import numpy as np
import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity
from sklearn.neighbors import NearestNeighbors
from typing import List, Dict, Any, Tuple

from app.services.synthetic_data_generator import generate_synthetic_data

class ContentBasedEngine:
    def __init__(self, songs: List[Dict[str, Any]]):
        self.songs = songs
        self.vectorizer = TfidfVectorizer(token_pattern=r"(?u)\b\w+\b")
        self.tfidf_matrix = None
        self._fit()

    def _fit(self):
        if not self.songs:
            return
        corpus = []
        for s in self.songs:
            tags = s.get("tags", {})
            weather_str = " ".join(tags.get("weather", []))
            time_str = " ".join(tags.get("time_of_day", []))
            activity_str = " ".join(tags.get("activity", []))
            mood_str = " ".join(tags.get("mood", []))
            genre = s.get("genre", "")
            doc = f"{genre} {weather_str} {time_str} {activity_str} {mood_str}"
            corpus.append(doc)

        self.tfidf_matrix = self.vectorizer.fit_transform(corpus)

    def rank(self, weather: str, time_of_day: str, activity: str, mood: str, target_energy: float = 0.5) -> Dict[str, float]:
        if not self.songs or self.tfidf_matrix is None:
            return {}

        query_doc = f"{weather} {time_of_day} {activity} {mood}"
        query_vec = self.vectorizer.transform([query_doc])

        sims = cosine_similarity(query_vec, self.tfidf_matrix).flatten()

        scores = {}
        for idx, s in enumerate(self.songs):
            base_sim = float(sims[idx])
            song_energy = s.get("energy", 0.5)
            energy_score = 1.0 - (abs(song_energy - target_energy) * 0.35)
            final_c_score = (base_sim * 0.70) + (energy_score * 0.30)
            scores[s["id"]] = float(final_c_score)

        return scores

class CollaborativeEngine:
    def __init__(self, songs: List[Dict[str, Any]], interactions: List[Dict[str, Any]]):
        self.songs = songs
        self.song_ids = [s["id"] for s in songs]
        self.interactions = interactions
        self.model = None
        self.user_item_matrix = None
        self.user_ids = []
        self._fit()

    def _fit(self):
        if not self.interactions or not self.song_ids:
            return

        df = pd.DataFrame(self.interactions)
        if df.empty or "user_id" not in df or "song_id" not in df:
            return

        pivot = df.pivot_table(index="user_id", columns="song_id", values="engagement_label", aggfunc="mean").fillna(0)
        
        # Ensure all dataset songs exist in matrix
        for sid in self.song_ids:
            if sid not in pivot.columns:
                pivot[sid] = 0.0

        self.user_item_matrix = pivot
        self.user_ids = list(pivot.index)

        if len(self.user_ids) > 1:
            n_neighbors = min(5, len(self.user_ids))
            self.model = NearestNeighbors(n_neighbors=n_neighbors, metric="cosine")
            self.model.fit(pivot.values)

    def rank(self, user_id: str) -> Tuple[Dict[str, float], bool]:
        """
        Returns (song_score_dict, is_cold_start).
        If user interaction count < 10, is_cold_start = True.
        """
        if self.user_item_matrix is None or user_id not in self.user_ids or self.model is None:
            return ({sid: 0.5 for sid in self.song_ids}, True)

        user_events = [e for e in self.interactions if e.get("user_id") == user_id]
        if len(user_events) < 10:
            return ({sid: 0.5 for sid in self.song_ids}, True)

        user_vec = self.user_item_matrix.loc[user_id].values.reshape(1, -1)
        distances, indices = self.model.kneighbors(user_vec)

        # Average recommendations of similar users
        neighbor_indices = indices.flatten()
        similar_users = self.user_item_matrix.iloc[neighbor_indices]
        collab_scores = similar_users.mean(axis=0).to_dict()

        # Normalize 0 to 1
        max_val = max(collab_scores.values()) if collab_scores and max(collab_scores.values()) > 0 else 1.0
        norm_scores = {sid: float(score / max_val) for sid, score in collab_scores.items()}

        return (norm_scores, False)

class HybridEngineV3:
    def __init__(self, dataset_path: str, synthetic_path: str, alpha_content: float = 0.6):
        self.dataset_path = dataset_path
        self.synthetic_path = synthetic_path
        self.alpha = alpha_content  # 0.6 Content-Based, 0.4 Collaborative
        self.songs: List[Dict[str, Any]] = []
        self.interactions: List[Dict[str, Any]] = []
        self.user_feedback: Dict[str, Dict[str, float]] = {}
        
        self.content_engine = None
        self.collab_engine = None
        self.is_trained = False
        self.load_and_train()

    def load_and_train(self):
        try:
            # 1. Load song library
            if os.path.exists(self.dataset_path):
                with open(self.dataset_path, "r", encoding="utf-8") as f:
                    self.songs = json.load(f)

            # 2. Load synthetic seed data
            if not os.path.exists(self.synthetic_path):
                generate_synthetic_data(self.dataset_path, self.synthetic_path, 750)

            if os.path.exists(self.synthetic_path):
                with open(self.synthetic_path, "r", encoding="utf-8") as f:
                    self.interactions = json.load(f)

            # 3. Fit Content & Collaborative engines
            self.content_engine = ContentBasedEngine(self.songs)
            self.collab_engine = CollaborativeEngine(self.songs, self.interactions)
            self.is_trained = True
            print(f"[HybridEngineV3] Trained on {len(self.songs)} songs and {len(self.interactions)} interaction logs.")
        except Exception as e:
            print(f"[HybridEngineV3] Training fallback: {e}")
            self.is_trained = False

    def record_feedback(self, user_id: str, song_id: str, action: str):
        if user_id not in self.user_feedback:
            self.user_feedback[user_id] = {}
        current = self.user_feedback[user_id].get(song_id, 1.0)
        if action == "like":
            self.user_feedback[user_id][song_id] = min(current + 0.35, 2.0)
        elif action == "skip":
            self.user_feedback[user_id][song_id] = max(current - 0.45, 0.1)

        # Log new interaction
        label = 2 if action == "like" else (0 if action == "skip" else 1)
        self.interactions.append({
            "event_id": f"real_{len(self.interactions)+1}",
            "user_id": user_id,
            "song_id": song_id,
            "action": action,
            "engagement_label": label,
            "synthetic": False
        })

    def recommend(
        self,
        weather: str,
        time_of_day: str,
        activity: str,
        mood: str,
        user_id: str = "demo_user",
        top_n: int = 10,
        target_energy: float = 0.5
    ) -> Dict[str, Any]:
        # Graceful fallback check
        if not self.is_trained or not self.songs or not self.content_engine:
            return self._fallback_recommend(weather, time_of_day, activity, mood, top_n)

        # 1. Content-based scores
        content_scores = self.content_engine.rank(weather, time_of_day, activity, mood, target_energy)

        # 2. Collaborative scores & cold-start check
        collab_scores, is_cold_start = self.collab_engine.rank(user_id) if self.collab_engine else ({}, True)

        # 3. Hybrid blend
        effective_alpha = 1.0 if is_cold_start else self.alpha
        user_weights = self.user_feedback.get(user_id, {})
        ranked_songs = []

        for s in self.songs:
            sid = s["id"]
            c_score = content_scores.get(sid, 0.5)
            col_score = collab_scores.get(sid, 0.5)

            raw_hybrid = (effective_alpha * c_score) + ((1 - effective_alpha) * col_score)
            mult = user_weights.get(sid, 1.0)
            final_score = raw_hybrid * mult

            match_pct = int(min(max(final_score * 100, 52), 99))

            # Reasons
            reasons = []
            tags = s.get("tags", {})
            if weather in tags.get("weather", []):
                reasons.append(f"Fits {weather.capitalize()} Weather")
            if activity in tags.get("activity", []):
                reasons.append(f"Matches {activity.capitalize()}")
            if mood in tags.get("mood", []):
                reasons.append(f"Matches {mood.capitalize()} Mood")
            if not reasons:
                reasons.append("ML Hybrid Match")

            scopy = dict(s)
            scopy["match_score"] = match_pct
            scopy["content_score"] = round(c_score, 2)
            scopy["collaborative_score"] = round(col_score, 2)
            scopy["context_reasons"] = reasons
            ranked_songs.append(scopy)

        ranked_songs.sort(key=lambda x: x["match_score"], reverse=True)

        return {
            "is_cold_start": is_cold_start,
            "alpha_content_weight": effective_alpha,
            "songs": ranked_songs[:top_n]
        }

    def _fallback_recommend(self, weather: str, time_of_day: str, activity: str, mood: str, top_n: int) -> Dict[str, Any]:
        """Phase 1 Rule-based fallback if ML model fails"""
        print("[HybridEngineV3] Using Phase 1 Rule-based Fallback")
        results = []
        for s in self.songs:
            scopy = dict(s)
            scopy["match_score"] = 75
            scopy["context_reasons"] = ["Fallback Rule Match"]
            results.append(scopy)
        return {"is_cold_start": True, "alpha_content_weight": 1.0, "songs": results[:top_n]}
