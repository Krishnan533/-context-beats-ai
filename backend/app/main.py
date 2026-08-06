from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.routers import recommend, special_modes, context, ml_admin

app = FastAPI(
    title="Context Beats API",
    description="Context-aware music recommendation service powering personalized playlists based on location, weather, activity, and mood.",
    version="1.0.0"
)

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
        "service": "Context Beats Music Recommendation Engine",
        "version": "1.0.0",
        "endpoints": {
            "recommend": "POST /api/recommend",
            "feedback": "POST /api/feedback",
            "weather": "GET /api/context/weather",
            "activity": "POST /api/context/activity",
            "mood": "POST /api/context/mood",
            "docs": "/docs"
        }
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("app.main:app", host="0.0.0.0", port=8000, reload=True)
