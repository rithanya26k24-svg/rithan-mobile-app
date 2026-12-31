# SeniorSync

> **Chest No:** `SeniorSync`  
> **Platform:** Android (Flutter)  
> **Latest Release:** `v1.0.0` — [Download SeniorSync.apk](apk/SeniorSync.apk)  
> **Status:** `Completed`

--

## Description

<!-- Write a clear, engaging 6–8 line description covering:
  1. What the app is and the real-world problem it solves.
  2. Who the target users are.
  3. Core workflows (what a user can actually do end-to-end).
  4. What makes the experience smooth, safe, or practical.
  5. Whether it runs offline/locally or connects to a backend.
  6. The overall design approach (e.g., accessible Material 3 UI). -->

SeniorSync is a responsive senior community management app that makes it easier for members and administrators to coordinate everyday community activities.
It is designed for senior members, community managers, volunteers, administrators, and families who need a clear view of club events and reminders.
Members can create an account, sign in, browse activities, view accessible venues, follow reminders, and check their attendance from one mobile-friendly interface.
Administrators can manage members, events, venues, attendance records, reminders, and community announcements.
The app uses Flutter and Material 3 with responsive layouts, large touch targets, clear hierarchy, and matching light and dark themes.
Data is stored locally through SharedPreferences, so event, venue, member, attendance, reminder, and session information remains available on the device.
Registration and login include password validation and salted password hashing; seeded accounts are provided only for local demonstration and testing.
The current release is a complete local prototype, with an API-ready service structure prepared for a future cloud or REST backend.

---

## Outcome

<!-- Summarize the concrete results achieved by this application in 3–5 lines or bullets. -->

- **User Impact:** Gives senior community members a simple way to stay informed about activities, check their schedules, and receive timely reminders.
- **Functional Deliverable:** A working Flutter prototype with role-based dashboards, authentication, event and venue management, attendance, reminders, announcements, and a release APK.
- **Quality & Reliability:** Includes unit and widget tests, password and email validation, local persistence, responsive layouts, and Flutter static analysis support.

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter, Dart |
| **UI & Design** | Material 3 (`ThemeData`, light/dark themes, responsive layout) |
| **State Management** | `ChangeNotifier` with `AppState` |
| **Local Storage / DB** | SharedPreferences-backed local repository |
| **Media & Device APIs** | Core Flutter APIs; reminder records represent device-level notifications |
| **Testing & Quality** | `flutter_test`, `flutter analyze` |
| **Version Control** | Git, GitHub (`commit-progression-changelog-builder` workflow) |

---

## Key Features

- **Role-Based Authentication:** Separate member and administrator experiences with registration, login, logout, password reset, and persistent sessions.
- **Event Discovery:** Browse fitness, health, workshop, cultural, and social events with hosts, schedules, venues, capacities, and descriptions.
- **Attendance Tracking:** Administrators can mark members present or absent, while members can review their check-in history.
- **Reminders:** Create prioritized reminders for events or personal activities and mark them completed.
- **Venue Management:** Review wheelchair access, parking, medical support, contact details, capacity, and venue notes.
- **Community Announcements:** Publish and view important updates such as volunteer requests and accessibility notices.
- **Accessible Responsive UI:** Material 3 themes, adaptive grids, clear labels, and an interface for common phone and tablet widths.

---

## Screenshots

<!-- Replace or add screenshots saved inside assets/screenshots/ -->

| App Shell | `<Screen 2>` | `<Screen 3>` |
| :---: | :---: | :---: |
| ![App Shell](assets/screenshots/01-app-shell.png) | `<!-- assets/screenshots/02-...png -->` | `<!-- assets/screenshots/03-...png -->` |

---

## App Icon (Optional)

To set a custom Android app icon:
1. Upload a square PNG image to `assets/icon.png` (recommended `1024×1024`).
2. Run inside `Source-Code/`:
   ```bash
   flutter pub get
   dart run flutter_launcher_icons
   ```
3. Rebuild the app/APK.

> **No image?** Just leave it — if `assets/icon.png` isn't added, the default Flutter icon stays as-is and nothing breaks.

---

## Latest Release & APK

- **Version:** `v1.0.0`
- **Build Command:** `flutter build apk --release`
- **APK File:** [`apk/`](apk/) → `apk/<AppName>.apk`
- **Changelog Entry:** See the top section of [CHANGELOG.md](CHANGELOG.md) for the latest release notes and commit progression.

---

## Project Structure

```text
.
├── Source-Code/        # Flutter application (lib/, android/, web/, test/, pubspec.yaml)
├── apk/                # Compiled release APK build output
├── assets/
│   └── screenshots/    # App screenshots embedded in README & documentation
├── .agents/            # Commit progression changelog builder skill
├── setup/              # Setup scripts (setup.ps1, setup.sh) & workflow instructions
├── CHANGELOG.md        # Two-commit progression log & release history
└── README.md           # Project overview & latest release documentation
```

---

## Getting Started (How to Run)

### Prerequisites
- Flutter SDK (latest stable)
- Android Studio / Android SDK & JDK (for Android builds)
- Git

### Run Locally
```bash
# 1. Clone the repository
git clone <your-repo-url>
cd <repo-folder>

# 2. Install Flutter dependencies
cd Source-Code
flutter pub get

# 3. Run the app
flutter run
```

### Build Release APK
```bash
cd Source-Code
flutter build apk --release
```
Copy the generated APK from `Source-Code/build/app/outputs/flutter-apk/app-release.apk` into `apk/<AppName>.apk`.

---

## Testing & Verification

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze` | Run before release |
| Unit & Widget Tests | `flutter test` | Security, authentication, data, and welcome-screen tests |
| Release Build | `flutter build apk --release` | Android release APK |
| Device / Emulator Test | `flutter run` | Verify Android and responsive layouts on target devices |

---

## Limitations & Future Scope

- **Current Limitations:** The app uses device-local SharedPreferences data and does not synchronize across devices or users.
- **Future Enhancements:** Add a cloud backend, real-time notifications, image uploads, notification permissions, accessibility preferences, and expanded reporting.

---

## Changelog

Every milestone is tracked using a two-commit progression workflow.  
View the full history in [CHANGELOG.md](CHANGELOG.md).
