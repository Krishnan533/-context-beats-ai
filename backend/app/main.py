from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.routers import recommend, special_modes, context, ml_admin

app = FastAPI(
    title="AI Context-Aware Music Recommendation System API",
    description="Backend service providing real-time context-aware music recommendations using FastAPI and Scikit-Learn Hybrid Recommender.",
    version="3.0.0"
)

# Enable CORS for Flutter mobile/web clients
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(recommend.router)
app.include_router(special_modes.router)
app.include_router(context.router)
app.include_router(ml_admin.router)

@app.get("/")
def root():
    return {
        "status": "healthy",
        "service": "AI-Powered Context-Aware Music Recommendation Engine",
        "version": "3.0.0 (Phase 3 Hybrid ML Engine Active)",
        "endpoints": {
            "recommend": "POST /api/recommend",
            "retrain_model": "POST /api/model/retrain",
            "model_status": "GET /api/model/status",
            "weather": "GET /api/context/weather",
            "activity": "POST /api/context/activity",
            "mood": "POST /api/context/mood",
            "aggregate": "POST /api/context/aggregate",
            "docs": "/docs"
        }
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("app.main:app", host="0.0.0.0", port=8000, reload=True)
