# Context Beats AI — Live Presentation & Demo Script

> **Duration**: 3 to 5 Minutes  
> **Target Audience**: Project Evaluators, Tech Recruiters, or Engineering Teams

---

## 📋 Pre-Demo Checklist

- [ ] FastAPI Backend running locally (`python -m uvicorn app.main:app --port 8000`).
- [ ] Flutter app running on Chrome Web or connected mobile device.
- [ ] Laptop sound unmuted for Spotify 30-second preview clips.

---

## 🎬 Live Walkthrough Script

### Step 1: Introduction & Problem Statement (30 Seconds)
- **Speaker**: *"Hi everyone! Most music apps today recommend songs based solely on what you listened to in the past — but they are context-blind. Listening to upbeat pop while working out is great, but that same playlist feels jarring on a rainy evening or during an intense study session."*
- **Action**: Show the home screen of **Context Beats AI**.
- **Point out**: Highlight the **Live Context Card** showing live auto-sensed weather, activity, time of day, and location type.

---

### Step 2: Live Auto-Sensing & Special Mode Override (60 Seconds)
- **Speaker**: *"Our Flutter app uses real GPS, weather APIs, and accelerometer motion variance to auto-sense context. In addition, we built a strict priority resolution system for Special Modes."*
- **Action**:
  1. Open **Settings** screen and toggle **Developer / Debug Simulator Mode** ON.
  2. Set weather to `storm`.
  3. Return to Home Screen.
- **Point out**: Show the **Emergency / Relax Mode Banner** smoothly sliding in and explain that heavy rain triggers an immediate priority override to soothing ambient tracks.

---

### Step 3: Spotify 30-Second Preview & Audio Player (60 Seconds)
- **Speaker**: *"Every recommendation returned by our ML engine is enriched with official Spotify Web API metadata."*
- **Action**:
  1. Tap the **Play** button on a top-ranked song card.
  2. Play the 30-second preview clip.
  3. Point to the **Album Artwork** and the **Spotify 30s Clip** badge on the mini player.
  4. Tap a track without direct MP3 stream to show the **"Open in Spotify"** button using `url_launcher`.

---

### Step 4: Dynamic Feedback Learning Loop (45 Seconds)
- **Speaker**: *"Recommendations improve dynamically as you listen through our real-time feedback loop."*
- **Action**:
  1. Tap the **Like (❤️)** button on a track.
  2. Tap **Skip (⏭️)** on another track.
- **Point out**: Explain how feedback hits `/api/feedback`, updating interaction weights in real-time so skipped songs are demoted while liked tracks receive match boosts.

---

### Step 5: Geofencing & Tech Architecture (45 Seconds)
- **Speaker**: *"In the Settings screen, users can customize lat/lon coordinates for Home, College, and Gym. The app automatically calculates Haversine distances to adapt recommendations based on location boundary."*
- **Action**: Show Geofence settings screen.

---

### Step 6: Closing & Technical Highlights (30 Seconds)
- **Speaker**: *"Under the hood, our backend runs FastAPI with a Scikit-Learn Hybrid ML engine combining TF-IDF content filtering and KNN collaborative filtering. The entire backend is covered by an automated Pytest suite with 20 out of 20 passing tests."*
- **Action**: Display `python -m pytest` output in terminal.
- **Closing**: *"Thank you! I'm happy to answer any questions."*
