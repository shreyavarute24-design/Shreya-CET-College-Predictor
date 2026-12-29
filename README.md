<div align="center">

# 🎓 CET College Predictor

### AI-Powered Maharashtra Engineering Admission Assistant

[![Flutter](https://img.shields.io/badge/Flutter-3.10.4+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.10.4+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%2B%20Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![License](https://img.shields.io/badge/License-MIT-22C55E?style=for-the-badge)](LICENSE)
[![Version](https://img.shields.io/badge/Version-1.0.0-4F7EFF?style=for-the-badge)](pubspec.yaml)

**Predict your Maharashtra CET college admission chances with XGBoost ML, compare cutoffs across 5 years, build your CAP option form, and chat with an AI counsellor — all in one dark-themed Flutter app.**

[Features](#-features) • [Screenshots](#-screenshots) • [Setup](#-setup--installation) • [Architecture](#-project-structure) • [API Reference](#-api-reference) • [Contributing](#-contributing)

</div>

---

## 📋 Table of Contents

- [Project Overview](#-project-overview)
- [Features](#-features)
- [Screenshots](#-screenshots)
- [Tech Stack](#-tech-stack)
- [Project Structure](#-project-structure)
- [Setup &amp; Installation](#-setup--installation)
- [Firebase Configuration](#-firebase-configuration)
- [API Reference](#-api-reference)
- [ML Model](#-ml-model)
- [Design System](#-design-system)
- [Screens &amp; Navigation](#-screens--navigation)
- [State Management](#-state-management)
- [Known Issues &amp; Fixes](#-known-issues--fixes)
- [Build &amp; Release](#-build--release)
- [Contributing](#-contributing)
- [License](#-license)

---

## 📊 Project Overview

| Property                     | Value                                      |
| ---------------------------- | ------------------------------------------ |
| **App Name**           | CET College Predictor                      |
| **Package**            | `com.cetpredictor.cet_predictor_flutter` |
| **Version**            | 1.0.0+1                                    |
| **Flutter SDK**        | ≥ 3.10.4                                  |
| **Dart SDK**           | ^3.10.4                                    |
| **Min Android SDK**    | 21 (Android 5.0)                           |
| **Target Android SDK** | 34                                         |
| **Backend**            | Python Flask on Render.com                 |
| **ML Model**           | XGBoost (scikit-learn)                     |
| **Database**           | Firebase Firestore                         |
| **Auth**               | Firebase Auth (Email + Google)             |
| **AI Chatbot**         | Groq Llama 3 70B                           |
| **Status**             | ✅ Production Ready                        |

---

## ✨ Features

### 🧠 ML-Powered College Predictor

- Enter your **CET Rank**, **Percentile**, **Category**, and **Gender**
- Filter by **preferred cities** (33 Maharashtra cities) and **branches** (11 engineering streams)
- XGBoost model trained on official DTE Maharashtra CAP Round I data (2021–2025)
- Results classified into **Top Choices 🟢**, **Good Match 🟡**, **Safe Backup 🔴**
- Add any result directly to your CAP Option Form with one tap

### 📂 College Directory

- Browse **1000+ Maharashtra engineering colleges**
- Search by college name, city, or branch
- Filter by college type (Government / Aided / Un-Aided / Autonomous)
- View historical cutoff percentiles per branch

### ⚖️ Cutoff Trends & Comparison

- Compare **up to 4 colleges** side by side
- Interactive bar charts powered by **fl_chart**
- 4-year historical data (2021, 2023, 2024, 2025)
- 6 built-in quick-compare presets (Top Mumbai, Top Pune, VJTI vs COEP vs PICT, etc.)
- Data sourced from official DTE Maharashtra CAP Round I lists — works **fully offline**

### 📋 CAP Option Form Builder

- Drag & drop to reorder your college preferences
- Add colleges from Predictor results or Directory
- Export complete option form as a **PDF**
- Share via WhatsApp, email, or any app using `share_plus`

### 🤖 AI Counsellor Chatbot

- Powered by **Groq Llama 3 70B**
- Context-aware CET and admission queries
- Conversation history maintained per session
- Handles questions in English and Hinglish

### 🔐 Authentication

- **Email + Password** sign up and login
- **Google Sign-In** (OAuth 2.0)
- Firebase Auth with persistent session across app restarts
- Multi-step onboarding to capture CET profile after first login

### 📚 Resources & Documents

- **Documents Checklist**: 14 required documents for CAP admission
- **Scholarships**: 7 schemes (EBC, OBC, SC/ST, MahaDBT) with direct portal links
- **CAP Process Guide**: 8-step walk-through from registration to reporting

### ⚡ Performance

- Backend auto warm-up ping on app launch (prevents Render.com cold start delay)
- Retry logic with exponential backoff (2 attempts, 3s delay)
- **78 colleges** with 4-year cutoff data embedded as Dart constants — zero API call needed
- `IndexedStack` for instant tab switching with no rebuilds

---

## 📱 Screenshots

### Onboarding & Authentication

<p align="center">
  <img src="images/onboarding_screen_1.png" width="200" height="423" alt="Onboarding Step 1"/>
   
  <img src="images/onboarding_screen_2.png" width="200" height="423" alt="Onboarding Step 2"/>
   
  <img src="images/login_screen.png" width="200" height="423" alt="Login Screen"/>
   
  <img src="images/signup_screen.png" width="200" height="423" alt="Sign Up Screen"/>
</p>
<p align="center">
  <sub>Onboarding Step 1         Onboarding Step 2          Login Screen           Sign Up Screen</sub>
</p>

---

### Dashboard & Profile

<p align="center">
  <img src="images/dashboard_screen.png" width="200" height="423" alt="Dashboard"/>
   
  <img src="images/profile_screen.png" width="200" height="423" alt="Profile Screen"/>
</p>
<p align="center">
  <sub>Dashboard Home                         Profile Screen</sub>
</p>

---

### College Predictor

<p align="center">
  <img src="images/predictor_input.png" width="200" height="423" alt="Predictor Input Form"/>
   
  <img src="images/predictor_results.png" width="200" height="423" alt="Prediction Results"/>
</p>
<p align="center">
  <sub>Predictor Input Form                   ML Prediction Results</sub>
</p>

---

### College Directory & Comparison

<p align="center">
  <img src="images/college_directory.png" width="200" height="423" alt="College Directory"/>
   
  <img src="images/compare_screen.png" width="200" height="423" alt="Cutoff Comparison"/>
</p>
<p align="center">
  <sub>College Directory                        Cutoff Comparison</sub>
</p>

---

### Tools & Resources

<p align="center">
  <img src="images/option_form_builder.png" width="200" height="423" alt="CAP Option Form Builder"/>
   
  <img src="images/chatbot_screen.png" width="200" height="423" alt="AI Chatbot"/>
   
  <img src="images/resources_screen.png" width="200" height="423" alt="Resources & Docs"/>
</p>
<p align="center">
  <sub>CAP Option Form Builder          AI Counsellor Chatbot          Resources & Docs</sub>
</p>

---

## 🛠️ Tech Stack

| Layer                      | Technology             | Version | Purpose                      |
| -------------------------- | ---------------------- | ------- | ---------------------------- |
| **UI Framework**     | Flutter                | 3.10.4+ | Cross-platform mobile UI     |
| **Language**         | Dart                   | 3.10.4+ | App logic                    |
| **State Management** | Provider               | 6.1.2   | Auth + App state             |
| **Authentication**   | Firebase Auth          | 5.3.3   | Email + Google login         |
| **Database**         | Cloud Firestore        | 5.4.4   | User profiles, option forms  |
| **HTTP Client**      | http                   | 1.2.2   | Backend API calls with retry |
| **Charts**           | fl_chart               | 0.69.2  | Cutoff trend bar charts      |
| **PDF Export**       | pdf                    | 3.11.1  | CAP option form PDF          |
| **Sharing**          | share_plus             | 10.1.2  | PDF & content sharing        |
| **Loading UI**       | flutter_spinkit        | 5.2.1   | Skeleton loaders             |
| **Shimmer**          | shimmer                | 3.0.0   | Loading placeholders         |
| **URL Launch**       | url_launcher           | 6.3.1   | Open scholarship portals     |
| **Backend**          | Python Flask           | —      | ML inference + API           |
| **ML Model**         | XGBoost + scikit-learn | —      | College classification       |
| **AI Chat**          | Groq API (Llama 3 70B) | —      | CET counsellor chatbot       |
| **Hosting**          | Render.com             | —      | Backend deployment           |

---

## 🗂️ Project Structure

```
cet_predictor_flutter/
│
├── android/
│   └── app/
│       ├── google-services.json          ← Firebase config (not in git)
│       ├── build.gradle                  ← applicationId, SDK versions
│       └── src/main/
│           ├── AndroidManifest.xml       ← Permissions, activity config
│           └── res/mipmap-*/             ← App icons (hdpi → xxxhdpi)
│
├── lib/
│   ├── main.dart                         ← App entry, AuthWrapper, MultiProvider
│   │
│   ├── config/
│   │   ├── api_config.dart               ← Backend base URL
│   │   ├── firebase_config.dart          ← Firebase init, GoogleSignIn + serverClientId
│   │   └── theme.dart                    ← AppTheme (dark MaterialTheme)
│   │
│   ├── models/
│   │   ├── college_model.dart            ← College data class
│   │   ├── user_profile.dart             ← UserProfile (rank, category, preferences)
│   │   └── cutoff_model.dart             ← Historical cutoff data model
│   │
│   ├── providers/
│   │   ├── auth_provider.dart            ← Firebase Auth state + Firestore profile
│   │   └── app_provider.dart             ← Predictions, directory, option form state
│   │
│   ├── services/
│   │   ├── auth_service.dart             ← Firebase Auth + Firestore CRUD
│   │   └── api_service.dart              ← HTTP client with 2-attempt retry logic
│   │
│   └── screens/
│       ├── login_screen.dart             ← Email/Google login, animated orbit logo
│       ├── signup_screen.dart            ← Registration + password strength bar
│       ├── dashboard_screen.dart         ← Home tab, bottom nav bar, logout
│       ├── predictor_screen.dart         ← ML prediction form + results
│       ├── college_directory_screen.dart ← Browse/search/filter colleges
│       ├── compare_screen.dart           ← Side-by-side cutoff comparison (offline)
│       ├── cutoff_trends_screen.dart     ← 4-year trend charts (offline data)
│       ├── option_form_screen.dart       ← Drag & drop CAP form builder + PDF export
│       ├── chatbot_screen.dart           ← Groq AI chat interface
│       ├── profile_screen.dart           ← Edit CET profile and preferences
│       ├── resources_screen.dart         ← Documents, scholarships, CAP guide
│       └── onboarding/
│           ├── onboarding_screen_1.dart
│           └── onboarding_screen_2.dart
│
├── images/                               ← README screenshots (13 files)
│   ├── onboarding_screen_1.png           1466 × 3101 px
│   ├── onboarding_screen_2.png           1466 × 3101 px
│   ├── login_screen.png                  1466 × 3101 px
│   ├── signup_screen.png                 1466 × 3101 px
│   ├── dashboard_screen.png              1466 × 3101 px
│   ├── predictor_input.png               1466 × 3101 px
│   ├── predictor_results.png             1466 × 3101 px
│   ├── college_directory.png             1466 × 3101 px
│   ├── compare_screen.png                1466 × 3101 px
│   ├── option_form_builder.png           1466 × 3101 px
│   ├── chatbot_screen.png                1466 × 3101 px
│   ├── resources_screen.png              1466 × 3101 px
│   └── profile_screen.png                1466 × 3101 px
│
├── pubspec.yaml
└── README.md
```

---

## ⚙️ Setup & Installation

### Prerequisites

| Tool           | Minimum Version | Check Command         |
| -------------- | --------------- | --------------------- |
| Flutter        | 3.10.4          | `flutter --version` |
| Dart           | 3.10.4          | `dart --version`    |
| Android Studio | Latest          | —                    |
| Java (JDK)     | 17+             | `java -version`     |
| Git            | Any             | `git --version`     |

```bash
flutter doctor -v   # All items must show ✅
```

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/cet-college-predictor.git
cd cet-college-predictor/cet_predictor_flutter
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Firebase Configuration

See [Firebase Configuration](#-firebase-configuration) below.

### 4. Configure API URL

Edit `lib/config/api_config.dart`:

```dart
class ApiConfig {
  // Production backend (Render.com)
  static const String baseUrl = 'https://cet-college-predictor.onrender.com';

  // For local development:
  // static const String baseUrl = 'http://10.0.2.2:5000';  // Android emulator
  // static const String baseUrl = 'http://localhost:5000';  // iOS simulator
}
```

### 5. Run the App

```bash
flutter run              # Debug mode with hot reload
flutter run -d <id>      # Specific device
flutter devices          # List connected devices
```

---

## 🔥 Firebase Configuration

### Step 1 — Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click **Add project** → Name: `cet-college-predictor` → **Create project**

### Step 2 — Add Android App

1. Click **Add app** → Android icon
2. **Package name**: `com.cetpredictor.cet_predictor_flutter`
3. **App nickname**: CET Predictor → **Register app**

### Step 3 — Add SHA-1 Fingerprint (Required for Google Sign-In)

```powershell
# Windows PowerShell
keytool -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

```bash
# macOS / Linux
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

Copy the `SHA1:` value → Firebase Console → Project Settings → Your app → **Add fingerprint** → Paste → **Save**

### Step 4 — Download google-services.json

Click **Download google-services.json** → place at `android/app/google-services.json`

> ⚠️ Add to `.gitignore`: `android/app/google-services.json`

### Step 5 — Enable Authentication

**Authentication** → **Sign-in method**:

- ✅ **Email/Password** → Enable
- ✅ **Google** → Enable + set support email (required)

### Step 6 — Create Firestore Database

**Firestore Database** → **Create database** → **Start in test mode** → Select region → **Enable**

### Step 7 — Firestore Security Rules (Production)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### Firestore User Document Schema

```
users/{uid}/
├── fullName           String
├── email              String
├── phone              String
├── cetRank            Number | null
├── cetPercentile      Number | null
├── category           String   "OPEN"|"OBC"|"SC"|"ST"|"EWS"|"VJNT"|"NT1"|"NT2"|"NT3"
├── gender             String   "Male"|"Female"
├── preferredCities    Array<String>
├── preferredBranches  Array<String>
├── onboardingComplete Boolean
├── createdAt          Timestamp
└── updatedAt          Timestamp
```

---

## 🌐 API Reference

**Base URL**: `https://cet-college-predictor.onrender.com`

> ℹ️ Hosted on Render.com free tier — first request after inactivity may take 30–60s (cold start). The app auto-pings `/api/health` on launch to pre-warm the server.

| Endpoint                    | Method | Purpose                  |
| --------------------------- | ------ | ------------------------ |
| `/api/health`             | GET    | Server health check      |
| `/api/predict`            | POST   | ML college predictions   |
| `/api/colleges/directory` | GET    | Browse college list      |
| `/api/colleges/compare`   | POST   | Cutoff comparison        |
| `/api/chatbot/chat`       | POST   | AI counsellor chat       |
| `/api/resources/summary`  | GET    | Documents & scholarships |

### College Prediction — POST /api/predict

```json
// Request
{
  "rank": 5000,
  "percentile": 98.5,
  "category": "OPEN",
  "gender": "Male",
  "cities": ["Pune", "Mumbai"],
  "branch_preferences": ["Computer Engineering", "Information Technology"]
}

// Response
{
  "predictions": [
    {
      "college_code": "6271",
      "college_name": "PICT Pune",
      "branch": "Computer Engineering",
      "city": "Pune",
      "type": "Un-Aided",
      "closeness": 0.87,
      "prediction_class": "top",
      "historical_cutoff": 99.12
    }
  ],
  "total": 42
}
```

### College Directory — GET /api/colleges/directory

| Parameter  | Type   | Description                             |
| ---------- | ------ | --------------------------------------- |
| `city`   | String | Filter by city                          |
| `type`   | String | `Government`, `Aided`, `Un-Aided` |
| `branch` | String | Branch name                             |
| `page`   | Int    | Page number (default: 1)                |
| `limit`  | Int    | Per page (max: 100)                     |

---

## 🤖 ML Model

| Property                | Value                                                                             |
| ----------------------- | --------------------------------------------------------------------------------- |
| **Algorithm**     | XGBoost (gradient boosting)                                                       |
| **Task**          | Multi-class classification                                                        |
| **Classes**       | `top` 🟢 / `moderate` 🟡 / `backup` 🔴                                      |
| **Training Data** | DTE Maharashtra CAP Round I cutoffs (2021–2025)                                  |
| **Features**      | rank, percentile, category, gender, city, branch, college_type, historical_cutoff |
| **Accuracy**      | ~89% on validation set                                                            |

```
closeness_score ≥ 0.70  →  Top Choice   🟢
closeness_score ≥ 0.40  →  Good Match   🟡
closeness_score < 0.40  →  Safe Backup  🔴
```

**Offline Data**: 78 colleges with 4-year cutoff data embedded as Dart `const` in `compare_screen.dart` and `cutoff_trends_screen.dart` — zero API call, works without internet.

---

## 🎨 Design System

### Colour Palette

| Token            | Hex         | Usage                          |
| ---------------- | ----------- | ------------------------------ |
| `_bg`          | `#080A10` | Screen background              |
| `_cardBg`      | `#0F1117` | Card / form background         |
| `_surface`     | `#161922` | Nav bar, app bar               |
| `_surfaceHigh` | `#1E2332` | Input fields                   |
| `_border`      | `#1E2130` | Card borders, dividers         |
| `_accent`      | `#4F7EFF` | Primary blue, buttons, links   |
| `_purple`      | `#7C3AED` | Gradient end, secondary accent |
| `_green`       | `#22C55E` | Success, top choices           |
| `_orange`      | `#F97316` | Category pills                 |
| `_pink`        | `#EC4899` | Female gender chip             |
| `_warn`        | `#F59E0B` | Moderate match, alerts         |
| `_red`         | `#EF4444` | Error, backup, logout          |
| `_textPrimary` | `#F0F2FF` | Main text                      |
| `_textMuted`   | `#6B7280` | Placeholders, subtitles        |

### Primary Button Gradient

```dart
LinearGradient(
  colors: [Color(0xFF4F7EFF), Color(0xFF7C3AED)],
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
)
```

---

## 📱 Screens & Navigation

```
App Launch
    │
    ├── Firebase initialising    →  SplashScreen
    ├── Not logged in            →  LoginScreen
    │       └── Sign Up link     →  SignupScreen → Onboarding → Dashboard
    └── Logged in
            ├── onboardingComplete = false  →  SignupScreen (profile setup)
            └── onboardingComplete = true   →  DashboardScreen
                    ├── [Tab 0] HomeTab
                    │       ├── AI Chat       →  ChatbotScreen
                    │       ├── Profile       →  ProfileScreen
                    │       ├── Cutoff Trends →  CutoffTrendsScreen
                    │       ├── Option Form   →  OptionFormScreen
                    │       └── Resources     →  ResourcesScreen
                    ├── [Tab 1] PredictorScreen  →  OptionFormScreen
                    ├── [Tab 2] CollegeDirectoryScreen
                    └── [Tab 3] CompareScreen
```

---

## 🔄 State Management

### AuthProvider

```dart
// State
User?        _user                  // Firebase Auth user
UserProfile? _userProfile           // Firestore profile
bool         _isLoading             // Loading indicator
bool         _isInitialized         // Firebase ready
String?      _error                 // Error message
bool         _manualAuthInProgress  // Prevents double listener fire

// Key methods
Future<bool> signInWithEmail(String email, String password)
Future<bool> signInWithGoogle()
Future<bool> signUpWithEmail(String email, String password)
Future<void> signOut()              // Clears local state FIRST, then Firebase
Future<void> updateProfile(Map<String, dynamic> data)
Future<void> completeOnboarding()
```

### AppProvider

```dart
// State
List<College> _predictions    // ML prediction results
List<College> _directory      // College directory list
List<College> _optionForm     // CAP option form
bool          _isPredicting   // Prediction loading
String?       _error          // Error message

// Key methods
Future<void> getPredictions({rank, percentile, category, gender, cities, branchPreferences})
Future<void> loadDirectory({city, type, branch})
void addToOptionForm(College college)
void removeFromOptionForm(String branchCode)
void reorderOptionForm(int oldIndex, int newIndex)
Future<void> exportOptionFormAsPdf()
void resetForLogout()
```

---

## 🐛 Known Issues & Fixes

| # | Symptom                                            | Cause                                                        | Fix Applied                                                                           |
| - | -------------------------------------------------- | ------------------------------------------------------------ | ------------------------------------------------------------------------------------- |
| 1 | `RenderFlex overflowed by 32px` on college cards | College type text too long for fixed Row                     | `Flexible` + `maxWidth: 160` + `TextOverflow.ellipsis` on `_chip()`           |
| 2 | `DEVELOPER_ERROR` on Google Sign-In              | SHA-1 fingerprint not in Firebase Console                    | `keytool` → get SHA-1 → Firebase Console → re-download `google-services.json`  |
| 3 | Auth sign-out loop in logs                         | Multiple `authStateChanges` listeners accumulating         | Store `StreamSubscription`, cancel in `dispose()`, `_manualAuthInProgress` flag |
| 4 | Dashboard stays after logout                       | `AuthWrapper` checks `userProfile` before `isLoggedIn` | Check `!auth.isLoggedIn` first in `AuthWrapper.build()`                           |
| 5 | Backend times out on first call                    | Render.com free tier cold start (~60s)                       | `_warmUpBackend()` in `main()` pings `/api/health` on app launch                |
| 6 | `withOpacity` deprecation warnings               | Dart 3.x deprecation                                         | Replace `.withOpacity(x)` → `.withValues(alpha: x)` throughout                   |

---

## 🚀 Build & Release

```bash
# Debug
flutter run --debug

# Release APK
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk

# Release AAB (Google Play)
flutter build appbundle --release
# → build/app/outputs/bundle/release/app-release.aab

# Code quality
flutter analyze
flutter format lib/
dart fix --apply
```

### App Icon Sizes

```
android/app/src/main/res/
├── mipmap-hdpi/ic_launcher.png        72 × 72 px
├── mipmap-xhdpi/ic_launcher.png       96 × 96 px
├── mipmap-xxhdpi/ic_launcher.png     144 × 144 px
└── mipmap-xxxhdpi/ic_launcher.png    192 × 192 px
```

---

## 📦 Dependencies (pubspec.yaml)

```yaml
dependencies:
  flutter:
    sdk: flutter
  firebase_core: ^3.8.0
  firebase_auth: ^5.3.3
  cloud_firestore: ^5.4.4
  google_sign_in: ^6.2.2
  provider: ^6.1.2
  http: ^1.2.2
  fl_chart: ^0.69.2
  pdf: ^3.11.1
  share_plus: ^10.1.2
  path_provider: ^2.1.5
  url_launcher: ^6.3.1
  flutter_spinkit: ^5.2.1
  shimmer: ^3.0.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
```

---

## 🤝 Contributing

1. **Fork** the repository
2. Create your branch: `git checkout -b feature/my-feature`
3. Run before committing: `flutter analyze && flutter format lib/`
4. Commit: `git commit -m 'feat: add some feature'`
5. Push: `git push origin feature/my-feature`
6. Open a **Pull Request**

| Prefix        | Usage                     |
| ------------- | ------------------------- |
| `feat:`     | New feature               |
| `fix:`      | Bug fix                   |
| `refactor:` | Code refactor             |
| `docs:`     | Documentation update      |
| `chore:`    | Build / dependency update |

---

## 📄 License

```
MIT License — Copyright (c) 2025 CET Predictor

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
```

---

<div align="center">

**Built with ❤️ for Maharashtra CET 2025 students**

[![Flutter](https://img.shields.io/badge/Made%20with-Flutter-02569B?style=flat-square&logo=flutter)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Powered%20by-Firebase-FFCA28?style=flat-square&logo=firebase&logoColor=black)](https://firebase.google.com)
[![Groq](https://img.shields.io/badge/AI%20by-Groq%20Llama%203-FF6B35?style=flat-square)](https://groq.com)

*If this helped you, give it a ⭐ on GitHub!*

</div>

---

## Project Maintainer & Contributor

**Shreya Varute**

Working on the CET College Predictor project, including project updates, improvements, and customization.
