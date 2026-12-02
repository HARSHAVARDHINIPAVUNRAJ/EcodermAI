# EcoDerm AI – Complete Setup Guide

## Prerequisites

| Tool | Version | Download |
|------|---------|----------|
| Flutter | 3.16+ | [flutter.dev](https://flutter.dev/docs/get-started/install) |
| Dart | 3.0+ | Included with Flutter |
| Python | 3.9+ | [python.org](https://www.python.org/downloads/) |
| Android Studio | Latest | [developer.android.com](https://developer.android.com/studio) |
| Xcode | 14+ (macOS) | Mac App Store |
| VS Code | Latest | [code.visualstudio.com](https://code.visualstudio.com/) |

---

## Step 1 – Clone & Install Dependencies

```bash
# Install Flutter packages
flutter pub get

# Install Python backend
cd backend
python -m venv venv
source venv/bin/activate      # Windows: venv\Scripts\activate
pip install -r requirements.txt
cd ..
```

---

## Step 2 – Firebase Setup

1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Create a new project called **ecoderm-ai**
3. Enable these services:
   - **Authentication** → Sign-in methods → Email/Password + Google
   - **Firestore Database** → Start in production mode
   - **Storage** → Default bucket
   - **Cloud Messaging** (for push notifications)

4. **Android app:**
   - Register app with package name: `com.ecoderm.ai`
   - Download `google-services.json`
   - Place it in `android/app/google-services.json`

5. **iOS app:**
   - Register app with bundle ID: `com.ecoderm.ai`
   - Download `GoogleService-Info.plist`
   - Place it in `ios/Runner/GoogleService-Info.plist`

6. **Backend service account:**
   - Firebase Console → Project Settings → Service Accounts
   - Click "Generate new private key"
   - Save as `backend/firebase-credentials.json`

7. **Update `lib/firebase_options.dart`:**
   - Replace all `YOUR_*` values with your actual Firebase config values
   - Or run: `flutterfire configure` (requires FlutterFire CLI)

8. **Deploy Firestore rules:**
   ```bash
   firebase deploy --only firestore:rules
   firebase deploy --only storage
   ```

---

## Step 3 – API Keys

Edit `backend/.env`:

```env
OPENWEATHER_API_KEY=your_key    # https://openweathermap.org/api (free tier)
GOOGLE_PLACES_API_KEY=your_key  # Google Cloud Console → Enable Places API
SECRET_KEY=generate_random_64_char_string
FIREBASE_CREDENTIALS_PATH=firebase-credentials.json
FIREBASE_STORAGE_BUCKET=your-project-id.appspot.com
```

Update `lib/core/constants/app_constants.dart`:
```dart
static const String openWeatherApiKey = 'your_key';
static const String googleMapsApiKey  = 'your_key';
```

Update Android manifest and iOS Info.plist with your Google Maps key.

---

## Step 4 – Poppins Font

Download from [fonts.google.com/specimen/Poppins](https://fonts.google.com/specimen/Poppins):
- `Poppins-Light.ttf`
- `Poppins-Regular.ttf`
- `Poppins-Medium.ttf`
- `Poppins-SemiBold.ttf`
- `Poppins-Bold.ttf`

Place all 5 files in `assets/fonts/`.

---

## Step 5 – ML Model (Optional)

The app uses mock predictions if no model is present.

To train your own model:
```bash
cd backend
# Download HAM10000 or DermNet dataset, organize as described in ml/train_model.py
python ml/train_model.py --data_dir /path/to/dataset --epochs 30
# Model saved to: backend/ml/models/ecoderm_efficientnetb3.h5
```

Or download a pre-trained dermoscopy model and convert to `.h5` format.

---

## Step 6 – Run the App

### Flutter (Mobile)
```bash
# Check connected devices
flutter devices

# Run debug build
flutter run

# Run release build
flutter run --release

# Build APK
flutter build apk --release

# Build iOS IPA (macOS only)
flutter build ios --release
```

### Backend (FastAPI)
```bash
cd backend
source venv/bin/activate
uvicorn main:app --reload --host 0.0.0.0 --port 8000

# API docs available at:
# http://localhost:8000/docs       (Swagger UI)
# http://localhost:8000/redoc      (ReDoc)
```

---

## Project Structure Summary

```
ecoderm_ai/
├── lib/                     Flutter app (Dart)
│   ├── main.dart            App entry point
│   ├── firebase_options.dart Firebase config
│   ├── app/
│   │   ├── main_shell.dart  Bottom nav shell
│   │   └── router.dart      Named route navigation
│   ├── core/
│   │   ├── constants/       App constants, routes, strings
│   │   ├── models/          Data models (User, Weather)
│   │   ├── services/        Firebase, API, Location, Notification
│   │   ├── theme/           Colors, typography, light+dark themes
│   │   └── widgets/         Reusable UI components
│   └── features/
│       ├── auth/            Splash, Onboarding, Login, Register, OTP
│       ├── profile/         Profile setup + view
│       ├── dashboard/       Home screen with risk/weather/actions
│       ├── skin_analysis/   Camera, AI prediction, heatmap
│       ├── environment/     UV/AQI gauges, charts, alerts
│       ├── risk_assessment/ Score calculator + recommendations
│       ├── doctors/         Nearby dermatologists + map
│       ├── chatbot/         AI healthcare chat
│       ├── reports/         Scan history, PDF, trends
│       ├── settings/        App settings
│       └── emergency/       SOS, contacts, first aid
│
├── backend/                 FastAPI Python backend
│   ├── main.py              App factory
│   ├── requirements.txt     Python dependencies
│   ├── .env.example         Environment template
│   ├── ml/
│   │   ├── train_model.py   EfficientNetB3 training script
│   │   └── models/          Trained model files (.h5)
│   └── app/
│       ├── api/v1/          REST API endpoints
│       ├── core/            Config, Firebase, JWT security
│       ├── models/          Pydantic response models
│       └── services/        ML inference, risk calculator
│
├── android/                 Android platform config
├── ios/                     iOS platform config
├── assets/                  Images, fonts, animations
├── firestore.rules          Firestore security rules
├── storage.rules            Firebase Storage rules
├── firebase.json            Firebase project config
└── pubspec.yaml             Flutter dependencies
```

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `google-services.json not found` | Download from Firebase Console → Android app |
| `Fonts not found` | Download Poppins from Google Fonts → `assets/fonts/` |
| `Maps not rendering` | Add your Google Maps API key to AndroidManifest.xml |
| `Firebase permission denied` | Deploy `firestore.rules` using Firebase CLI |
| `Backend 401 Unauthorized` | User must be logged in — check Firebase Auth token |
| `Model predictions mock` | Place trained `.h5` in `backend/ml/models/` |
| `flutter pub get fails` | Run `flutter clean` then `flutter pub get` |
| `iOS build fails` | Run `cd ios && pod install` |

---

*EcoDerm AI v1.0.0 — Built with Flutter + FastAPI + Firebase + TensorFlow*
