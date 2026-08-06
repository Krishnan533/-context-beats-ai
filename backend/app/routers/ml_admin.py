from fastapi import APIRouter
from pydantic import BaseModel, Field
from typing import Optional
import os

from app.routers.recommend import ml_engine

router = APIRouter(prefix="/api/model", tags=["ML Admin & Model Operations"])

class RetrainRequest(BaseModel):
    alpha_content_weight: Optional[float] = Field(0.6, ge=0.0, le=1.0, description="Content-based weight (0.0 to 1.0)")
    generate_fresh_synthetic: Optional[bool] = False

@router.post("/retrain")
def retrain_model(req: RetrainRequest):
    """
    Retrains the Content-Based and Collaborative Filtering models on demand.
    """
    if req.alpha_content_weight is not None:
        ml_engine.alpha = req.alpha_content_weight

    if req.generate_fresh_synthetic:
        from app.services.synthetic_data_generator import generate_synthetic_data
        generate_synthetic_data(ml_engine.dataset_path, ml_engine.synthetic_path, 750)

    # Re-fit engines
    ml_engine.load_and_train()

    return {
        "status": "success",
        "message": "ML Hybrid Recommender model retrained successfully.",
        "model_status": {
            "is_trained": ml_engine.is_trained,
            "total_songs": len(ml_engine.songs),
            "total_interaction_logs": len(ml_engine.interactions),
            "alpha_content_weight": ml_engine.alpha,
            "collab_users_count": len(ml_engine.collab_engine.user_ids) if ml_engine.collab_engine else 0
        }
    }

@router.get("/status")
def model_status():
    """
    Returns current model status, training statistics, and active hyperparameter weights.
    """
    return {
        "status": "success",
        "model": "Scikit-Learn Hybrid Recommender V3",
        "is_trained": ml_engine.is_trained,
        "metrics": {
            "total_songs_in_catalog": len(ml_engine.songs),
            "total_interactions_logged": len(ml_engine.interactions),
            "collaborative_user_count": len(ml_engine.collab_engine.user_ids) if ml_engine.collab_engine else 0,
            "alpha_content_weight": ml_engine.alpha,
            "collaborative_weight": round(1.0 - ml_engine.alpha, 2),
            "cold_start_threshold_interactions": 10
        }
    }
