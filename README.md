# CET College Predictor - Flutter Project 📱

<p align="center">
<img src="https://flutter.dev/images/flutter-logo-sharing.png" alt="Flutter Logo" width="200">
</p>

**Production-ready mobile app for Maharashtra CET college predictions using XGBoost ML model, Firebase authentication, Groq AI chatbot, and comprehensive college database.**

## 📊 Project Overview

| Metric | Value |
|--------|-------|
| Version | 1.0.0+1 |
| SDK | Dart ^3.10.4 |
| Purpose | Engineering college recommendations based on CET score |
| Status | Production ready |

## 🎯 Key Features

- 🧠 **ML Predictions**: XGBoost model classifies colleges as Top Choices (🟢), Good Match (🟡), Safe Backup (🔴)
- 📂 **College Directory**: 1000+ colleges, search/filter by city, type, branch
- ⚖️ **Comparison**: Cutoff trends 2021-2025 (fl_chart)
- 📋 **CAP Form**: Drag & drop builder with PDF export
- 🤖 **AI Chatbot**: Groq Llama 70B for CET queries
- 🔐 **Auth**: Firebase (Email + Google)
- 📚 **Resources**: Documents, scholarships, important dates
- ⚡ **Performance**: Auto backend warm-up, retry logic

## 🖼️ Screenshot Gallery (Perfect 3-Column)

<p align="center">
<table>
<tr>
<td><img src="images/onboarding_screen_1.png" width="240" height="480" alt="Onboarding Screen 1"></td>
<td><img src="images/onboarding_screen_2.png" width="240" height="480" alt="Onboarding Screen 2"></td>
<td><img src="images/login_screen.png" width="240" height="480" alt="Login Screen"></td>
</tr>
</table>
</p>

<p align="center">
<table>
<tr>
<td><img src="images/signup_screen.png" width="240" height="480" alt="Signup Screen"></td>
<td><img src="images/dashboard_screen.png" width="240" height="480" alt="Dashboard"></td>
<td><img src="images/predictor_input.png" width="240" height="480" alt="Predictor Input"></td>
</tr>
</table>
</p>

<p align="center">
<table>
<tr>
<td><img src="images/predictor_results.png" width="240" height="480" alt="Prediction Results"></td>
<td><img src="images/college_directory.png" width="240" height="480" alt="College Directory"></td>
<td><img src="images/option_form_builder.png" width="240" height="480" alt="Option Form Builder"></td>
</tr>
</table>
</p>

<p align="center">
<table>
<tr>
<td><img src="images/chatbot_screen.png" width="240" height="480" alt="Chatbot"></td>
<td><img src="images/resources_screen.png" width="240" height="480" alt="Resources"></td>
<td><img src="images/profile_screen.png" width="240" height="480" alt="Profile"></td>
</tr>
</table>
</p>

<p align="center">
<table>
<tr>
<td><img src="images/compare_screen.png" width="240" height="480" alt="College Comparison"></td>
</tr>
</table>
</p>

## 🚀 Step-by-Step Setup

### Prerequisites
```
flutter doctor  # Flutter 3.10.4+
```

### Firebase Setup
1. [Firebase Console](https://console.firebase.google.com/)
2. **New Project** → `cet-college-predictor`
3. **Android App** → Package: `com.example.cet_predictor_flutter`
4. Download `google-services.json` → `android/app/`
5. Enable **Authentication** → Email + Google
6. **Firestore** → Test mode rules

### Install & Run
```
git clone <repo>
cd cet_predictor_flutter
flutter pub get
flutter run
```

### Release Build
```
flutter build apk --release
flutter build appbundle --release
```

## 🏗️ Complete Architecture

```
lib/
├── config/ (API, Firebase, Theme)
├── models/ (College, User, Comparison)
├── providers/ (AuthProvider, AppProvider)
├── screens/ (12 screens)
├── services/ (API with retry, Auth)
└── widgets/ (Server banner)
```

## 📦 Dependencies

```
firebase_core, firebase_auth, provider, http
fl_chart, pdf, share_plus, flutter_spinkit
```

## 🌐 Backend API

**URL**: `https://cet-college-predictor.onrender.com/api`

- `/predict` - Predictions
- `/colleges/directory` - Directory
- `/chatbot/chat` - AI Chat
- `/colleges/compare` - Comparison

## 🎨 Dark Theme
```
Background: #0D0F14
Primary: #4F7EFF
Success: #22C55E
```

## 📱 App Flow
```
Onboarding → Login → Dashboard → Predictor → Results → Compare → Form → Export
```

## 🤝 Contributing
Fork → Branch → `flutter analyze` → PR

## 📄 License
MIT

**Ready for GitHub!** ⭐

