# 📱 CET College Predictor - Flutter Project Analysis

---

## 1. Project Overview

| Attribute | Value |
|-----------|-------|
| **Project Name** | CET College Predictor |
| **Type** | Flutter Mobile Application |
| **Version** | 1.0.0 |
| **Purpose** | Find best engineering colleges in Maharashtra based on CET score |
| **Target Platform** | Android/iOS |
| **Current Status** | Fully Functional |

---

## 2. Technology Stack

| Category | Technology |
|----------|------------|
| Framework | Flutter 3.x |
| Language | Dart (SDK ^3.10.4) |
| State Management | Provider pattern |
| Authentication | Firebase Auth |
| HTTP Client | http package |
| Backend | Python Flask API (Render.com) |
| Charts | fl_chart |
| PDF Generation | pdf package |

---

## 3. Dependencies (pubspec.yaml)

```yaml
dependencies:
  flutter:
    sdk: flutter

  cupertino_icons: ^1.0.8
  
  # Firebase
  firebase_core: ^3.8.0
  firebase_auth: ^5.3.3
  cloud_firestore: ^5.5.1
  google_sign_in: ^6.2.2
  
  # State Management
  provider: ^6.1.2
  
  # Networking
  http: ^1.2.2
  
  # Local Storage
  shared_preferences: ^2.3.3
  
  # UI Components
  fl_chart: ^0.69.2
  flutter_spinkit: ^5.2.1
  shimmer: ^3.0.0
  
  # PDF & Export
  pdf: ^3.11.1
  path_provider: ^2.1.4
  share_plus: ^10.1.2
  
  # Utils
  url_launcher: ^6.3.1
  intl: ^0.19.0
  collection: ^1.18.0
```

---

## 4. Directory Structure

```
cet_predictor_flutter/lib/
│
├── config/
│   ├── api_config.dart          # Backend API URL & endpoints
│   ├── firebase_config.dart     # Firebase initialization
│   └── theme.dart               # App theming (colors, styles)
│
├── models/
│   ├── college_model.dart       # College data model
│   ├── comparison_model.dart    # Comparison data models
│   └── user_profile.dart        # User profile model
│
├── providers/
│   ├── app_provider.dart        # App state (predictions, filters, option form)
│   └── auth_provider.dart       # Auth state (Firebase auth)
│
├── screens/
│   ├── dashboard_screen.dart    # Main home with quick actions
│   ├── predictor_screen.dart    # CET score → college predictions
│   ├── college_directory_screen.dart  # Browse/search colleges
│   ├── compare_screen.dart      # Compare multiple colleges
│   ├── option_form_screen.dart  # CAP option form builder
│   ├── resources_screen.dart    # Documents & scholarships
│   ├── chatbot_screen.dart      # AI Chatbot
│   ├── profile_screen.dart      # User profile
│   ├── login_screen.dart        # Login with email/Google
│   ├── signup_screen.dart       # Registration
│   └── onboarding/              # Onboarding screens
│
├── services/
│   ├── api_service.dart         # API calls to Flask backend
│   └── auth_service.dart        # Firebase authentication
│
├── widgets/
│   └── server_wake_bind Banner.dart  # Server status banner
│
├── app_logo.dart                # App logo widget
└── main.dart                    # App entry point
```

---

## 5. API Configuration

### Backend Details
| Property | Value |
|----------|-------|
| Backend URL | `https://cet-college-predictor.onrender.com` |
| API Version | `/api` |
| Full Base URL | `https://cet-college-predictor.onrender.com/api` |

### AI Configuration
| Property | Value |
|----------|-------|
| AI Provider | Groq (replaced Gemini) |
| API Key | `***REMOVED***` |
| Model | `llama-3.3-70b-versatile` |

### Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/health` | GET | Health check |
| `/predict` | POST | College predictions |
| `/colleges/directory` | GET | College directory |
| `/colleges/search` | GET | Search colleges |
| `/colleges/compare` | POST | Compare colleges |
| `/colleges/cities` | GET | Get cities list |
| `/colleges/branches` | GET | Get branches list |
| `/colleges/types` | GET | Get college types |
| `/colleges/recommendations` | POST | Get recommendations |
| `/chatbot/chat` | POST | AI chatbot |
| `/chatbot/greeting` | GET | Chatbot greeting |
| `/resources/summary` | GET | Resources summary |
| `/resources/documents` | GET | Documents list |
| `/resources/scholarships` | GET | Scholarships list |

---

## 6. Data Models

### College Model
```dart
class College {
  final String? collegeCode;
  final String? collegeName;
  final String? city;
  final String? type;
  final double? historicalCutoff;
  final String? branch;
  final String? branchCode;
  final String? quotaCategory;
  final int? rank;
  final double? closeness;
  final String? url;
}
```

### User Profile Model
- `uid` - User ID
- `email` - Email address
- `name` - Full name
- `cetRank` - CET rank
- `cetPercentile` - CET percentile
- `category` - Category (OPEN, OBC, SC, ST, etc.)
- `gender` - Gender (Male/Female)
- `preferredBranches` - List of preferred branches
- `preferredCities` - List of preferred cities
- `onboardingComplete` - Onboarding status

### Comparison Model
```dart
class ComparisonData {
  final String collegeCode;
  // ... cutoff data per year
}

class CutoffYearData {
  final String year;
  // ... cutoff values
}

class ComparisonResult {
  final Map<String, ComparisonData> comparisonData;
  // ... metadata
}
```

---

## 7. Features Implemented

| Feature | Status | Description |
|---------|--------|-------------|
| College Predictor | ✅ | ML-based predictions using XGBoost model |
| College Directory | ✅ | Search & filter colleges |
| College Comparison | ✅ | Compare cutoffs across years |
| Option Form Builder | ✅ | Drag-drop + PDF export |
| Resource Vault | ✅ | Documents, scholarships, important dates |
| AI Chatbot | ✅ | Groq-powered assistant |
| User Authentication | ✅ | Email/password + Google Sign-In via Firebase |
| Backend Warm-up | ✅ | Pre-ping on startup for faster response |

---

## 8. Key Screens

### 1. LoginScreen
- Email/password authentication
- Google Sign-In
- Animated UI with custom painters

### 2. SignupScreen
- User registration
- Profile setup (CET rank, category, preferences)

### 3. DashboardScreen
- Quick action buttons
- Recent predictions
- Server status banner

### 4. PredictorScreen
- Input CET rank and percentile
- Select category, gender, cities, branches
- Display predictions categorized as:
  - 🟢 Top Choices (HIGH)
  - 🟡 Good Match (MODERATE)
  - 🔴 Safe Options (BACKUP)

### 5. CollegeDirectoryScreen
- Search colleges
- Filter by city, type
- View college details

### 6. CompareScreen
- Select multiple colleges
- Compare cutoff trends
- Branch-wise comparison

### 7. OptionFormScreen
- Add colleges to option form
- Drag to reorder
- Auto-rank by preference
- Export as PDF

### 8. ResourcesScreen
- Important documents
- Scholarship information
- Key dates
- Tips for CAP filling

### 9. ChatbotScreen
- AI-powered chatbot
- Quick replies
- CET-related queries

### 10. ProfileScreen
- View/edit profile
- CET score management
- Preference settings

---

## 9. State Management (Provider)

### AppProvider
Manages:
- College predictions
- Filter options (cities, branches, types, categories)
- Option form management (add, remove, reorder)
- Backend connection status
- Loading states
- Error handling

### AuthProvider
Manages:
- Firebase authentication state
- User session
- User profile data
- Login/logout transitions

---

## 10. Special Features

### Server Warm-up
- Pre-pings backend on app startup
- Handles Render.com free tier cold start (15+ seconds)
- Reduces wait time when user reaches Predictor screen

### Retry Logic
- Exponential backoff for API calls
- Maximum retries: 2 (when server awake), 5 (cold start)
- Broadcasts status to UI via ServerStatusNotifier

### Multi-select Filters
- Support for multiple city selection
- Support for multiple branch selection
- Fallback to hardcoded lists if backend unavailable

### PDF Export
- Option form can be exported as PDF
- Share via share_plus package

---

## 11. App Flow

```
┌─────────────┐
│   Splash    │
└──────┬──────┘
       │
       ▼
┌─────────────────────────────────────────┐
│          AuthWrapper Widget             │
├─────────────────────────────────────────┤
│  ┌───────────┐    ┌─────────────────┐  │
│  │ Not Logged│    │ Logged In       │  │
│  │   In      │    │                 │  │
│  └─────┬─────┘    └────────┬────────┘  │
│        │                   │            │
│        ▼                   ▼            │
│  ┌──────────┐       ┌───────────┐      │
│  │ Login/   │       │ Dashboard │      │
│  │ Signup   │       │  Screen   │      │
│  └──────────┘       └─────┬─────┘      │
│                           │             │
│         ┌─────────────────┼───────────┐ │
│         │                 │           │ │
│         ▼                 ▼           ▼ ▼
│  ┌────────────┐ ┌────────────┐ ┌──────────┐
│  │ Predictor  │ │ Directory  │ │ Compare  │
│  └────────────┘ └────────────┘ └──────────┘
│         │                 │           │
│         ▼                 ▼           ▼
│  ┌────────────────────────────────────────┐
│  │         Option Form Builder            │
│  └────────────────────────────────────────┘
```

---

## 12. API Service Features

### Retry Mechanism
- Handles Render.com cold start
- Exponential backoff: 3s, 6s, 12s, 24s (capped at 30s)
- UI banner shows retry status

### Response Handling
- Empty body detection (cold start)
- HTML error page detection
- JSON parsing with error handling
- 502/503 status code handling

---

## 13. Theme & Design

### Colors
| Color | Hex | Usage |
|-------|-----|-------|
| Background | `#0D0F14` | Main background |
| Surface | `#161922` | Cards, containers |
| Border | `#252A36` | Borders, dividers |
| Accent | `#4F7EFF` | Primary actions |
| Accent Purple | `#7C3AED` | Gradients |
| Text Primary | `#F0F2FF` | Main text |
| Text Muted | `#6B7280` | Secondary text |
| Success | `#22C55E` | Success states |
| Warning | `#F59E0B` | Warning states |
| Error | `#FF6B6B` | Error states |

---

## 14. Backend Integration

### Connection Flow
1. App starts → `_warmUpBackend()` pings health endpoint
2. User navigates to Predictor
3. Server should be awake (if pinged early enough)
4. If still waking → show retry banner
5. Predictions fetched and displayed

### Error Handling
- Network errors → Retry with backoff
- Timeout → Show "Server waking up" message
- Auth errors → Redirect to login

---

## 15. Build Configuration

### Android
- minSdkVersion: 21
- targetSdkVersion: 34
- Google Services: Enabled (google-services.json)

### iOS
- Framework: Flutter
- CocoaPods: Required

---

## 16. Summary

This is a **production-ready Flutter application** for Maharashtra CET college predictions. It features:

- ✅ Modern Flutter architecture with Provider
- ✅ Firebase authentication
- ✅ ML-powered college predictions
- ✅ AI chatbot integration
- ✅ PDF export capability
- ✅ Beautiful dark-themed UI
- ✅ Robust error handling with retry logic
- ✅ Backend warm-up for better UX

The app communicates with a Flask backend hosted on Render.com, which provides:
- XGBoost ML model for predictions
- College directory with filters
- Comparison endpoints
- AI chatbot (Groq/Llama)
- Resource vault

---

*Generated on: Flutter Project Analysis*
*Project: CET College Predictor*
*Version: 1.0.0*

