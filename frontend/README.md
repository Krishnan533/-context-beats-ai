# Context Beats AI — Flutter Frontend

Flutter mobile & web application delivering an auto-sensing, context-aware music player interface styled with a dark glassmorphic design system.

---

## 📂 Folder Structure

```
frontend/
├── lib/
│   ├── main.dart                   # Application entry point & theme initialization
│   ├── models/
│   │   ├── song_model.dart         # Song data model with Spotify previews & links
│   │   └── context_state.dart      # UserContext state snapshot model
│   ├── providers/
│   ├── recommendation_provider.dart # Provider state manager & audio player coordinator
│   ├── services/
│   │   ├── api_service.dart        # REST API HTTP client with 8s timeouts
│   │   ├── location_service.dart   # Geolocator stream & permission rationale handler
│   │   ├── activity_service.dart   # Accelerometer motion variance & speed classifier
│   │   ├── geofence_service.dart   # Haversine distance geofence detector
│   │   └── sensor_service.dart     # Motion threshold helper utilities
│   ├── views/
│   │   ├── home_screen.dart        # Main dashboard screen
│   │   ├── login_screen.dart       # Authentication / Guest login screen
│   │   └── settings_screen.dart    # Geofence & Debug Mode settings screen
│   └── widgets/
│       ├── context_header.dart     # Live context status card
│       ├── context_simulator.dart  # Manual developer debug controls
│       ├── special_mode_banner.dart# Animated priority mode banner
│       ├── song_card.dart          # Ranked song item with Spotify preview play button
│       └── player_bar.dart         # Sticky mini audio player bar
├── pubspec.yaml                    # Flutter dependencies & metadata
└── web/                            # Web configuration files
```

---

## ⚙️ State Management (Provider)

The application uses the `Provider` package (`RecommendationProvider`) to manage state reactively:
- **Auto-Sensing Mode**: Coordinates `LocationService` (100m `distanceFilter`), `ActivityService` (1.5s accelerometer sampling window with 30s debouncing), and live weather.
- **Developer Debug Mode**: Toggleable in Settings to allow manual simulator testing of edge cases (e.g. storms or voice shortcuts).
- **Audio Coordination**: Controls `just_audio` player streams for 30-second Spotify preview clips and handles fallback launchers via `url_launcher`.
- **App Lifecycle Guard**: Implements `WidgetsBindingObserver` to pause battery-consuming sensor streams when the app is backgrounded and resume when foregrounded.

---

## 📱 Permissions Required

| Permission | Android / iOS Requirement | Purpose |
| :--- | :--- | :--- |
| **Location (GPS)** | `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` | Used to auto-detect weather and geofence locations (Home/College/Gym). |
| **Sensors** | `HIGH_SAMPLING_RATE_SENSORS` | Accelerometer motion analysis to detect Walking vs Running vs Driving. |
| **Internet** | `INTERNET` | Communication with FastAPI backend and Spotify audio CDN. |

---

## 🛠️ Running the App

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on Chrome Web
flutter run -d chrome

# 3. Run on Physical USB Mobile Device
flutter run
```
