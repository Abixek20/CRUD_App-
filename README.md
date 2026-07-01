# CRUD App (Flutter + SQLite + Firebase)

A beginner-friendly Flutter application with SQLite authentication, per-user CRUD operations, and Google Sign-In via Firebase.

---

## Features

- **Splash Screen** — "Welcome" text with bouncing dots animation for 3 seconds, then routes to Login or Home based on session state.
- **Login** — Email + password fields with a disabled login button until both fields are filled. Includes Google Sign-In option.
- **Register** — First name, last name, email, password, confirm password with full validation (required fields, email format, password length, password match).
- **Home Screen** — Welcome card with user's full name, live list of all records below, floating + button to add new records, logout button in AppBar.
- **Record List** — Each record shows its ID and full name. Tap any row to open an edit/delete dialog.
- **Record Detail Dialog** — Pre-filled editable form with Save, Delete, Cancel, and Display as JSON buttons.
- **Display as JSON** — Shows the selected record's data as formatted, selectable JSON in an overlay dialog.
- **Google Sign-In** — Firebase-backed Google authentication. First-time Google users are automatically registered in the local database.
- **Persistent Session** — App remembers the logged-in user across restarts until logout is pressed.
- **Per-User Database** — Each user gets their own separate SQLite database file. Data is never lost and never mixes between accounts.

---

## Tech Stack

| Tool | Purpose |
|---|---|
| Flutter | UI framework |
| sqflite | SQLite database (Android/iOS native) |
| path_provider | Locates device storage for database files |
| path | Builds file paths safely |
| shared_preferences | Saves login session across app restarts |
| firebase_core | Firebase initialization |
| firebase_auth | Firebase Authentication for Google Sign-In |
| google_sign_in | Native Google account picker |

---

## Project Structure

```
lib/
├── main.dart                      # App entry point, Firebase init
├── models/
│   ├── user_model.dart            # User data structure
│   └── record_model.dart          # CRUD record structure
├── databases/
│   ├── auth_database.dart         # auth.db — register/login
│   └── crud_database.dart         # crud_<email>.db — per-user CRUD
├── viewmodels/
│   ├── auth_viewmodel.dart        # Login/register/logout/Google Sign-In logic
│   └── crud_viewmodel.dart        # Create/Read/Update/Delete logic
├── views/
│   ├── splash_screen.dart         # Splash with bouncing dots animation
│   ├── login_screen.dart          # Login + Google Sign-In
│   ├── register_screen.dart       # Registration with validation
│   └── home_screen.dart           # Home with live record list + FAB
└── widgets/
    └── crud_dialog.dart           # CreateRecordDialog + RecordDetailDialog
```

---

## Database Design

### 1. Authentication Database (`auth.db`)

| Column | Type | Notes |
|---|---|---|
| id | INTEGER (PK) | Auto-increment |
| first_name | TEXT | Required |
| last_name | TEXT | Required |
| email | TEXT | Required, unique |
| password | TEXT | Plain text (blank for Google accounts) |

### 2. CRUD Database (`crud_<sanitized_email>.db`)

A separate database file per user, named using their sanitized email (e.g. `crud_john_example_com.db`).

| Column | Type | Notes |
|---|---|---|
| id | INTEGER (PK) | Auto-increment |
| first_name | TEXT | Required |
| last_name | TEXT | Optional (nullable) |
| contact_no | INTEGER | Required, digits only |
| city | TEXT | Required |

---

## App Flow

```
App Start
    ↓
Splash Screen (3 seconds, bouncing dots)
    ↓
Check SharedPreferences for saved session
    ↓
 ┌──────────────┴──────────────┐
 │                             │
Logged in?               Not logged in?
 │                             │
Home Screen              Login Screen
```

### Authentication Flow
- **Email/Password Register** → validates → saves to `auth.db` → redirects to Login
- **Email/Password Login** → checks `auth.db` → saves session → navigates to Home
- **Google Sign-In** → Firebase picker → creates/finds local `auth.db` record → saves session → navigates to Home
- **Logout** → clears SharedPreferences + Firebase/Google session → returns to Login

### Home Screen Flow
- Records load automatically on screen open
- Tap **+** (FAB) → Create Record dialog appears
- Fill form → tap Create → record appears in list instantly
- Tap any row → Record Detail dialog with pre-filled fields
- **Save** → updates record in DB → list refreshes
- **Delete** → confirmation → removes record → list refreshes
- **Display as JSON** → shows record as formatted JSON in overlay
- **Cancel** → closes dialog

---

## Setup Instructions

### Prerequisites
- Flutter SDK (stable channel)
- Android Studio (for Android SDK)
- JDK 17 (configured via `flutter config --jdk-dir`)
- Firebase project with Google Sign-In enabled

### 1. Clone the repo
```bash
git clone https://github.com/your-username/crud_app.git
cd crud_app
```

### 2. Add Firebase config
Place your `google-services.json` inside:
```
android/app/google-services.json
```

### 3. Install dependencies
```bash
flutter pub get
```

### 4. Build APK
```bash
flutter build apk --debug
```

APK output: `build/app/outputs/flutter-apk/app-debug.apk`

> **Note:** This app uses `sqflite` which requires native SQLite support. It only runs on Android, iOS, or desktop — not Flutter Web.

---

## Android Configuration

`android/app/build.gradle.kts` requires:
```kotlin
android {
    ndkVersion = "27.0.12077973"
    defaultConfig {
        minSdk = 23
    }
}
```

`android/gradle.properties` requires:
```properties
kotlin.incremental=false
org.gradle.daemon=false
org.gradle.parallel=true
org.gradle.caching=true
```

---

## Validation Rules

### Register Page
| Field | Rule |
|---|---|
| First Name | Required |
| Last Name | Required |
| Email | Required, valid email format |
| Password | Required, minimum 6 characters |
| Confirm Password | Must match Password |

### CRUD Record Form
| Field | Rule |
|---|---|
| First Name | Required |
| Last Name | Optional |
| Contact No | Required, digits only, minimum 7 digits |
| City | Required |

---

## Known Limitations

- Passwords are stored as plain text. For production, use a hashing library.
- Google Sign-In requires a valid `google-services.json` and SHA-1 fingerprint registered in Firebase Console.
- App does not support Flutter Web due to `sqflite` dependency.

---

## Files Never Committed to Git

The following are in `.gitignore` and should never be pushed:
- `build/` — auto-generated on every build
- `android/app/google-services.json` — contains private Firebase credentials
- `.dart_tool/`
- `.flutter-plugins`