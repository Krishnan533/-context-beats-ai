import datetime
from typing import Dict, Any, List
from app.config import settings

class FirebaseService:
    def __init__(self):
        self.in_memory_logs: List[Dict[str, Any]] = []
        self.db = None
        self._init_firebase()

    def _init_firebase(self):
        if settings.FIREBASE_CREDENTIALS_PATH:
            try:
                import firebase_admin
                from firebase_admin import credentials, firestore
                cred = credentials.Certificate(settings.FIREBASE_CREDENTIALS_PATH)
                firebase_admin.initialize_app(cred)
                self.db = firestore.client()
                print("[FirebaseService] Firestore initialized successfully.")
            except Exception as e:
                print(f"[FirebaseService] Firestore initialization fallback: {e}")

    def log_event(self, user_id: str, event_type: str, data: Dict[str, Any]):
        log_entry = {
            "user_id": user_id,
            "event_type": event_type,
            "data": data,
            "timestamp": datetime.datetime.utcnow().isoformat()
        }
        self.in_memory_logs.append(log_entry)

        if self.db:
            try:
                self.db.collection("listening_history").add(log_entry)
            except Exception as e:
                print(f"[FirebaseService] Error writing to Firestore: {e}")

    def get_user_logs(self, user_id: str) -> List[Dict[str, Any]]:
        return [log for log in self.in_memory_logs if log["user_id"] == user_id]

firebase_service = FirebaseService()
