# CRUD App (Flutter + SQLite)

A simple, beginner-friendly Flutter application demonstrating authentication and per-user CRUD operations using two separate SQLite databases.

---

## Features

- **Splash Screen** — Displays "Welcome" with a rotating dots animation for 3 seconds, then routes to Login (first time) or Home (if already logged in).
- **Login** — Email + password fields, login button enabled only when both fields are filled.
- **Register** — First name, last name, email, password, confirm password, with full field validation (required fields, valid email format, password length, password match).
- **Home Screen** — Welcome message with the logged-in user's name, logout button, and a button that opens a CRUD operations popup.
- **CRUD Operations** — Create, Read, Update, Delete records in a table with 4 columns: `first_name`, `last_name` (optional), `contact_no` (numbers only), `city`.
- **Persistent Session** — Once logged in, the app skips straight to the Home Screen on next launch, until the user logs out.
- **Per-User Database** — Each user gets their own separate CRUD database file, so data never mixes between accounts and is never lost.

---

## Tech Stack

| Tool | Purpose |
|---|---|
| Flutter | UI framework |
| sqflite | SQLite database access |
| path_provider | Locates device storage path for database files |
| path | Builds file paths safely |
| shared_preferences | Remembers the logged-in user's session |

---

## Project Structure

```
lib/
├── main.dart                      # App entry point
├── models/
│   ├── user_model.dart            # User data structure
│   └── record_model.dart          # CRUD record data structure
├── databases/
│   ├── auth_database.dart         # auth.db — handles register/login
│   └── crud_database.dart         # crud_<email>.db — handles CRUD per user
├── viewmodels/
│   ├── auth_viewmodel.dart        # Login/register/logout/session logic
│   └── crud_viewmodel.dart        # Create/Read/Update/Delete logic
├── views/
│   ├── splash_screen.dart         # Splash screen with animation
│   ├── login_screen.dart          # Login page
│   ├── register_screen.dart       # Register page
│   └── home_screen.dart           # Home page after login
└── widgets/
    └── crud_dialog.dart           # CRUD popup dialogs (Create/Read/Update/Delete)
```

---

## Database Design

### 1. Authentication Database (`auth.db`)
Stores all registered user accounts.

| Column | Type | Notes |
|---|---|---|
| id | INTEGER (PK) | Auto-increment |
| first_name | TEXT | Required |
| last_name | TEXT | Required |
| email | TEXT | Required, unique |
| password | TEXT | Stored as plain text |

### 2. CRUD Database (`crud_<sanitized_email>.db`)
A **separate database file is created per user**, named using their sanitized email (e.g., `crud_john_example_com.db`). This means:
- Each user's records are completely isolated from other users.
- Data is never deleted when a user logs out — it persists on the device permanently.

| Column | Type | Notes |
|---|---|---|
| id | INTEGER (PK) | Auto-increment |
| first_name | TEXT | Required |
| last_name | TEXT | Optional (nullable) |
| contact_no | INTEGER | Required, numbers only |
| city | TEXT | Required |

---

## How It Works

### App Launch Flow
```
App Start
   ↓
Splash Screen (3 seconds, rotating dots animation)
   ↓
Check SharedPreferences for saved session
   ↓
 ┌─────────────┴─────────────┐
 │                           │
Logged in?                Not logged in?
 │                           │
Home Screen              Login Screen
(shows saved user)
```

### Authentication Flow
1. **Register** → validates all fields → saves to `auth.db` → redirects to Login.
2. **Login** → checks email/password against `auth.db` → on success, saves session in `SharedPreferences` and navigates to Home.
3. **Logout** → clears the saved session → returns to Login Screen.

### CRUD Flow
1. From Home Screen, tap **CRUD Operations** → popup with 4 buttons appears.
2. **Create** → opens a form (first name, last name, contact, city) → validates → inserts into the current user's CRUD database.
3. **Read** → loads and displays all records belonging to the current user.
4. **Update** → select an existing record from a dropdown → edit fields → save changes.
5. **Delete** → select a record from a dropdown → confirms before deleting.

All database operations are wrapped in `try/catch` blocks to handle errors gracefully without crashing the app.

---

## Setup Instructions

### 1. Install dependencies
```bash
flutter pub get
```

### 2. Run the app
```bash
flutter run
```

> **Important:** This app uses `sqflite`, which requires native SQLite support. It will **not run on Flutter Web** (browser). Run it on an Android emulator, iOS simulator, or a physical device.

---

## Validation Rules

### Register Page
| Field | Rule |
|---|---|
| First Name | Required |
| Last Name | Required |
| Email | Required, must match valid email format |
| Password | Required, minimum 6 characters |
| Confirm Password | Must match Password |

### CRUD Record Form
| Field | Rule |
|---|---|
| First Name | Required |
| Last Name | Optional |
| Contact No | Required, digits only |
| City | Required |

---

## Notes for Developers

- The app uses a lightweight **MVVM-style** architecture: `models` define data shapes, `databases` handle SQLite queries, `viewmodels` contain business logic, and `views`/`widgets` handle UI only.
- State management uses Flutter's built-in `ChangeNotifier` + `ListenableBuilder` — no external state management packages, to keep things beginner-friendly.
- All code is heavily commented to explain *why*, not just *what*, for learning purposes.
- Passwords are stored in plain text as per project requirements. **This is not secure for production apps** — in a real-world app, passwords should be hashed (e.g., using `bcrypt` or `crypto`) before storage.

---

## Possible Future Improvements

- Hash passwords before storing them.
- Add "Forgot Password" functionality.
- Add search/filter on the Read records screen.
- Add pagination for large record sets.
- Add unit tests for the ViewModels and Database classes.
