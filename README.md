# EcoDerm AI
### Intelligent Environmental-Aware Skin Disease Prediction and Risk Assessment System

---

## Project Structure

```
ecoderm_ai/
├── lib/
│   ├── main.dart                        # App entry point
│   ├── firebase_options.dart            # Firebase configuration
│   ├── app/
│   │   ├── main_shell.dart              # Bottom navigation shell
│   │   └── router.dart                  # Named route navigation
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_constants.dart       # API keys, thresholds, labels
│   │   │   ├── app_routes.dart          # All named routes
│   │   │   └── app_strings.dart         # All UI strings
│   │   ├── theme/
│   │   │   ├── app_colors.dart          # Full color palette + helpers
│   │   │   ├── app_text_styles.dart     # M3 type scale
│   │   │   └── app_theme.dart           # Light + Dark Material3 themes
│   │   ├── services/
│   │   │   ├── firebase_service.dart    # Firebase Auth/Firestore/Storage
│   │   │   └── api_service.dart         # Dio HTTP client → FastAPI backend
│   │   └── widgets/
│   │       ├── app_button.dart          # Primary/outlined/gradient buttons
│   │       ├── app_card.dart            # Cards, metric cards, section headers
│   │       ├── app_text_field.dart      # Text inputs + dropdowns
│   │       ├── loading_overlay.dart     # Overlays + AI processing loader
│   │       └── empty_state.dart         # Empty/error/no-internet states
│   └── features/
│       ├── auth/                        # Splash, Onboarding, Login, Register, OTP
│       ├── profile/                     # 4-step profile setup + profile view
│       ├── dashboard/                   # Home with risk score, weather, quick actions
│       ├── skin_analysis/               # Camera capture, AI prediction, heatmap
│       ├── environment/                 # UV/AQI gauges, pollutants, weekly charts
│       ├── risk_assessment/             # Risk calculator, factor list, recommendations
│       ├── doctors/                     # Nearby dermatologists, map, call/directions
│       ├── chatbot/                     # AI healthcare Q&A chat
│       ├── reports/                     # Scan history, PDF, trend charts
│       ├── settings/                    # Dark mode, language, notifications, privacy
│       └── emergency/                   # SOS, emergency contacts, first aid
│
├── backend/
│   ├── main.py                          # FastAPI app factory
│   ├── requirements.txt
│   └── app/
│       ├── core/
│       │   ├── config.py                # Pydantic settings (env vars)
│       │   ├── database.py              # Firebase Admin SDK init
│       │   └── security.py             # JWT auth, password hashing
│       ├── api/v1/
│       │   ├── predict.py               # POST /predict (EfficientNetB3)
│       │   ├── risk_score.py            # POST /risk-score
│       │   ├── recommendations.py       # POST /recommendations
│       │   ├── chat.py                  # POST /chat
│       │   ├── reports.py               # GET/DELETE /reports
│       │   ├── environment.py           # GET /environment
│       │   └── users.py                 # GET/PUT/DELETE /users/me
│       ├── models/
│       │   └── prediction.py            # Pydantic response models + DiseaseInfo
│       └── services/
│           ├── ml_service.py            # EfficientNetB3 inference + Grad-CAM
│           └── risk_service.py          # Weighted risk score algorithm
│
├── android/
│   └── app/
│       ├── build.gradle
│       └── src/main/AndroidManifest.xml
├── ios/
│   └── Runner/Info.plist
└── pubspec.yaml
```

---

## Quick Start

### Flutter App

```bash
# Install dependencies
flutter pub get

# Run on device/emulator
flutter run

# Build APK
flutter build apk --release

# Build iOS
flutter build ios --release
```

### Backend

```bash
cd backend

# Create virtual environment
python -m venv venv
source venv/bin/activate   # Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Set environment variables (.env file)
cp .env.example .env
# Edit .env with your API keys

# Start development server
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

---

## Configuration Checklist

### Firebase
1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable: **Authentication** (Email/Password + Google), **Firestore**, **Storage**, **Cloud Messaging**
3. Download `google-services.json` → `android/app/`
4. Download `GoogleService-Info.plist` → `ios/Runner/`
5. Update `lib/firebase_options.dart` with your project values

### Google Maps
1. Enable **Maps SDK for Android**, **Maps SDK for iOS**, **Places API** in Google Cloud Console
2. Replace `YOUR_GOOGLE_MAPS_API_KEY` in:
   - `android/app/src/main/AndroidManifest.xml`
   - `ios/Runner/Info.plist`

### API Keys (`.env` file)
```
OPENWEATHER_API_KEY=your_key     # openweathermap.org
OPENAQ_API_KEY=your_key          # openaq.org
GOOGLE_PLACES_API_KEY=your_key   # Google Cloud Console
SECRET_KEY=generate_random_secret
```

### ML Model
- Place your trained EfficientNetB3 `.h5` file at `backend/ml/models/ecoderm_efficientnetb3.h5`
- The backend will use mock predictions if the file is not found

---

## Architecture

- **Flutter Frontend**: MVVM pattern, Provider/Riverpod state management
- **Backend**: FastAPI (Python), async endpoints, JWT auth
- **Database**: Firebase Firestore (NoSQL, real-time)
- **Storage**: Firebase Storage (images, PDFs)
- **ML**: TensorFlow EfficientNetB3, Grad-CAM explainability
- **Maps**: Google Maps SDK + Places API

## Technology Stack

| Layer | Technology |
|-------|-----------|
| Mobile | Flutter 3.x + Dart |
| State | Riverpod / Provider |
| Backend | FastAPI (Python 3.11) |
| Database | Firebase Firestore |
| Auth | Firebase Auth + JWT |
| Storage | Firebase Storage |
| ML | TensorFlow + EfficientNetB3 |
| Maps | Google Maps SDK |
| Weather | OpenWeatherMap API |
| Air Quality | OpenAQ API |
| Charts | fl_chart, syncfusion |

---

*EcoDerm AI — Protecting Skin Health Through Environmental Intelligence*
