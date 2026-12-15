<div align="center">

# Ticked.

**Organize your day with ease** — A Flutter productivity & task-management app featuring guest-first local persistence, real-time Firebase cloud sync, a weekly calendar planner, and an integrated focus timer.

<p>
  <img src="https://img.shields.io/badge/Flutter-Cross--Platform-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-%5E3.13.4-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/GetX-State%20%26%20Routing-8A2BE2?style=for-the-badge" alt="GetX" />
  <img src="https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase" />
</p>

<p>
  <a href="https://github.com/shahzaibalijamro/todo_mobile_app/releases/latest">Download APK</a> •
  <a href="#screenshots">Screenshots</a> •
  <a href="#key-features">Key Features</a> •
  <a href="#architecture--engineering-highlights">Architecture</a> •
  <a href="#tech-stack">Tech Stack</a> •
  <a href="#getting-started">Getting Started</a> •
  <a href="#roadmap">Roadmap</a>
</p>

</div>

---

## Overview

**Ticked** is a daily productivity application built with Flutter and GetX. It is designed around a frictionless **guest-first experience**: users can start creating and completing tasks immediately on-device via `SharedPreferences`, and whenever they choose to sign in with Email/Password or Google Sign-In, their local tasks can be seamlessly imported into Cloud Firestore for multi-device synchronization.

---

## Screenshots

<table>
  <tr>
    <td align="center" width="25%">
      <img src="app_screenshots/splash.png" width="190" alt="Splash Screen" />
      <br /><sub><b>Splash &amp; Session Restore</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="app_screenshots/login.png" width="190" alt="Login Screen" />
      <br /><sub><b>Sign In &amp; Guest Entry</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="app_screenshots/home.png" width="190" alt="Home Dashboard" />
      <br /><sub><b>Home Dashboard</b></sub>
    </td>
    <td align="center" width="25%">
      <img src="app_screenshots/add_task.png" width="190" alt="Add Task Bottom Sheet" />
      <br /><sub><b>Add / Edit Task Sheet</b></sub>
    </td>
  </tr>
</table>

<table>
  <tr>
    <td align="center" width="33%">
      <img src="app_screenshots/calendar.png" width="190" alt="Calendar View" />
      <br /><sub><b>Weekly Calendar Planner</b></sub>
    </td>
    <td align="center" width="33%">
      <img src="app_screenshots/focus.png" width="190" alt="Focus Mode Timer" />
      <br /><sub><b>Focus Timer Mode</b></sub>
    </td>
    <td align="center" width="33%">
      <img src="app_screenshots/profile.png" width="190" alt="Profile &amp; Preferences" />
      <br /><sub><b>Profile &amp; Preferences</b></sub>
    </td>
  </tr>
</table>

---

## Key Features

- **Flexible Authentication & Guest Mode**
  - Email/password sign-up, login, password reset emails, and a **Remember Me** session persistence option powered by Firebase Auth.
  - Native **Google Sign-In** support on Android and iOS.
  - Instant **Continue as Guest** mode with automatic session restoration on the splash screen.
- **Seamless Guest-to-Cloud Migration**
  - When a guest user signs in or creates an account, `GuestImportService` detects local guest tasks and prompts to batch-import them directly into Cloud Firestore (`users/{uid}/tasks`).
  - Includes `LegacyMigrationService` to safely migrate and deduplicate older local-account task data into guest mode.
- **Task Dashboard & Daily Progress**
  - Time-of-day greeting, live daily progress summary bar, and empty-state Lottie animation.
  - Create and edit tasks via bottom sheets with title, optional notes, date/time pickers, reminder toggle, and color-coded categories (`Work`, `Personal`, `Health`, `Learning`).
  - One-tap task completion toggling, swipe-to-delete (`Dismissible`), and a tile `⋮` popup menu (`Edit` / `Delete`) with a 5-second **Undo** snackbar.
- **Weekly Calendar Planner**
  - Interactive Monday–Sunday week strip with previous/next week navigation and dynamic month/year headers.
  - Displays up to three distinct color-coded category indicator dots beneath scheduled days and filters the task list for the selected date.
- **Focus Mode (Pomodoro Timer)**
  - Built-in countdown timer with **15 / 25 / 45-minute** presets and a circular progress ring.
  - Links directly to any incomplete task via a task-picker bottom sheet (`FocusTaskPickerSheet`), supports start/pause/resume/reset controls, and prompts to mark the active task completed when a session finishes.
- **Profile & Synced Preferences**
  - Account management for signed-in users (display name updates and verification-based email changes) alongside a clear upgrade path for guest users.
  - Reminder toggle and default reminder time preferences stored locally in `SharedPreferences` for guests or synced in real time via Firestore for signed-in accounts.

---

## Architecture & Engineering Highlights

The project follows a layered **GetX MVC + Repository** structure that decouples UI widgets from business logic and storage backends:

1. **Dual-Mode `TaskRepository` Abstraction**: `TaskController` operates against a single `TaskRepository` interface (`watchTasks`, `upsertTask`, `deleteTask`, `upsertAll`, `clear`). At runtime, it binds either `GuestTaskRepository` (JSON-serialized `SharedPreferences` stream) or `CloudTaskRepository` (real-time Cloud Firestore snapshots under `users/{uid}/tasks`), keeping all UI and controller code storage-agnostic.
2. **Scoped Reactive State & Dependency Injection**: Permanent core services (`AppUtils`, `UserRepository`, `AuthController`) are initialized in `main.dart`, while screen-scoped controllers (`MainController`, `TaskController`, `CalendarController`, `FocusController`, `ProfileController`) are bound via `MainBinding` and exposed through granular `Obx` rebuilds.
3. **Centralized Design Tokens & Named Routing**: All palette tokens, route constants, preference keys, Firestore collection paths, and asset references live under `lib/constants/`, paired with GetX named route definitions in `AppPages`.

```mermaid
flowchart TB
    Views["Views & Widgets (Home, Calendar, Focus, Profile, Auth)"] --> Controllers["GetX Controllers (Auth, Task, Calendar, Focus, Profile)"]
    Controllers --> TaskRepo["TaskRepository Interface"]
    Controllers --> UserRepo["UserRepository"]
    Controllers --> Migration["GuestImportService & LegacyMigrationService"]

    TaskRepo --> GuestRepo["GuestTaskRepository (SharedPreferences)"]
    TaskRepo --> CloudRepo["CloudTaskRepository (Cloud Firestore)"]
    UserRepo --> Firestore["Firebase Auth & Firestore"]
    Migration --> GuestRepo
    Migration --> CloudRepo
```

### Project Structure

```text
lib/
├── bindings/          # GetX route bindings (MainBinding)
├── constants/         # Colors, routes, pages, Firestore paths, asset & pref keys
├── controllers/       # Reactive state & business logic (Auth, Task, Calendar, Focus, Profile)
├── models/            # Task (with Category enum) and User data models
├── services/          # TaskRepository (Guest & Cloud), UserRepository, migration services
├── utils/             # Date/time formatting and enum helpers
├── views/             # Auth, Home, Calendar, Focus, Profile, and Main shell screens
├── widgets/           # Reusable task tiles, bottom sheets, pickers, dialogs, custom nav bar
├── firebase_options.dart
└── main.dart
test/
└── task_model_test.dart
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter (Dart SDK `^3.13.4`) |
| **State Management & Routing** | GetX (`get: ^4.7.3`) |
| **Backend & Auth** | Firebase Core, Firebase Auth, Cloud Firestore, Google Sign-In |
| **Local Persistence** | `shared_preferences` |
| **UI, Typography & Motion** | `google_fonts` (Figtree), `lottie`, `phosphoricons_flutter`, `cupertino_icons` |
| **Utilities** | `intl`, `uuid` |

---

## Getting Started

### Download Android APK

Want to try the app right away without building from source? Download the latest release APK from the [GitHub Releases](https://github.com/shahzaibalijamro/todo_mobile_app/releases/latest) page and install it on your Android device.

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed and on your `PATH` (Dart SDK `^3.13.4` compatible)
- An Android emulator, iOS simulator, physical device, or Chrome for Web

### Run Locally

1. **Clone the repository**
   ```bash
   git clone https://github.com/shahzaibalijamro/todo_mobile_app.git
   cd todo_mobile_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

4. **Run unit tests**
   ```bash
   flutter test
   ```

<details>
<summary><b>Firebase Configuration Note (for forks or custom Firebase projects)</b></summary>

The repository already includes `lib/firebase_options.dart` (Android &amp; Web) and `android/app/google-services.json` so you can run Guest Mode or connect out of the box on Android/Web. If you want to point the app to your own Firebase project:

1. Install the [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup) and run `flutterfire configure`.
2. In the Firebase Console, enable **Email/Password** and **Google** under **Authentication → Sign-in method**, and create a **Cloud Firestore** database.
3. For Android Google Sign-In, register your debug/release SHA-1 fingerprint in Firebase Project Settings.

</details>

---

## Roadmap

- [ ] **Local Push Notifications**: Connect `flutter_local_notifications` (or FCM) to schedule OS-level reminders using the existing task `reminder` flag and user default reminder time preferences.
- [ ] **Task Filtering &amp; Full List View**: Add category/status filters and wire up the full-list "See all" view.
- [ ] **iOS Firebase Setup**: Add `GoogleService-Info.plist` and iOS target options in `firebase_options.dart`.
- [ ] **Expanded Test Coverage**: Add controller and widget tests alongside the existing `Task` model unit tests.

---

## Author

**Shahzaib Ali Jamro**  
Repository: [github.com/shahzaibalijamro/todo_mobile_app](https://github.com/shahzaibalijamro/todo_mobile_app)
