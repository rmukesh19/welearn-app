# WeLearn — Full-Stack Mobile Learning App

Built from the provided WeLearn design system and screen mockups using:
- **Frontend**: Flutter (iOS & Android, Light & Dark themes, `Plus Jakarta Sans` + `Inter`, custom geometric `CustomPainter` artwork)
- **Backend**: Node.js + Express (`backend/`)
- **Database & Auth**: Firebase (Firestore + Firebase Auth via `firebase-admin`), with an automatic local in-memory seed fallback so the app runs immediately before Firebase credentials are configured.

## Project Structure

```
welearn-app/
├── backend/                  # Node.js + Express + Firebase Admin SDK API
│   ├── src/
│   │   ├── firebase.js       # Firebase Admin initialization (graceful fallback)
│   │   ├── seedData.js       # Seed data matching the WeLearn screens
│   │   ├── store.js          # Firestore / in-memory dual-mode data store
│   │   ├── server.js         # REST API (/api/v1/*)
│   │   └── seed.js           # One-command Firestore seeder (npm run seed)
│   ├── firestore.rules
│   ├── firestore.indexes.json
│   ├── firebase.json
│   └── .env.example
└── mobile/                   # Flutter app (iOS & Android)
    └── lib/
        ├── theme/welearn_theme.dart
        ├── models/welearn_models.dart
        ├── services/api_service.dart
        ├── state/app_state.dart
        ├── widgets/
        │   ├── geometric_art.dart
        │   └── welearn_components.dart
        └── screens/
            ├── auth/         # Splash, Onboarding, Sign In, Sign Up, OTP, Biometric, Reset Password, Security
            ├── home_screen.dart
            ├── explore_screen.dart
            ├── course_detail_screen.dart
            ├── lesson_player_screen.dart
            ├── quiz_screen.dart
            ├── my_courses_screen.dart
            ├── progress_screen.dart
            ├── certificate_screen.dart
            ├── community_screen.dart
            ├── profile_screen.dart
            ├── offline_downloads_screen.dart
            └── main_shell.dart
```

## Quick Start

### 1. Run the Node.js + Firebase Backend

```bash
cd backend
cp .env.example .env
# Optional: place your Firebase serviceAccountKey.json in backend/ to use live Firestore
npm install
npm run dev
```

API runs on `http://localhost:4000/api/v1`.
Once Firebase credentials are set in `.env`, seed Firestore with:

```bash
npm run seed
```

### 2. Run the Flutter App

```bash
cd mobile
flutter pub get
flutter run
```

> Tip: On an Android emulator, update `baseUrl` in `mobile/lib/services/api_service.dart` to `http://10.0.2.2:4000/api/v1`.
