# Patriata Token

A Flutter-based **token & queue management app** for clinics (Patriata Shareef / Astana Token). Patients get tokens, staff check patients, and admins manage tokens, view analytics, and export data.

## Features

- **Patient flow** – Patients log in and generate tokens via a simple form.
- **Check patient** – Dedicated screen for staff to verify and process patients.
- **Admin panel** – Manage all tokens, reserved tokens, view token graphs, and export to Excel.
- **Web dashboard** – View and manage tokens from the web (Flutter web).
- **Role-based access** – Separate experiences for Admin, Check Patient staff, and regular users (Firebase Auth).
- **Charts** – Token statistics and trends via `fl_chart`.
- **Export** – Export token data to Excel.

## Tech Stack

- **Flutter** – Cross-platform (Android, iOS, Web, Windows)
- **GetX** – State management & routing
- **Firebase** – Auth, Cloud Firestore, Realtime Database
- **fl_chart** – Charts
- **excel** – Excel export
- **google_fonts**, **font_awesome_flutter** – UI

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (SDK >=3.3.1)
- Firebase project (Auth, Firestore, Realtime Database)
- For mobile: Android Studio / Xcode as needed

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/patriata.git
cd patriata
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Firebase setup

- Create a Firebase project at [Firebase Console](https://console.firebase.google.com).
- Enable **Authentication** (e.g. Email/Password).
- Create **Cloud Firestore** and **Realtime Database** and set rules as required.
- For **Android/iOS**: add your app and download `google-services.json` (Android) / `GoogleService-Info.plist` (iOS) into the project (see [FlutterFire](https://firebase.flutter.dev)).
- For **web**: the app uses inline `FirebaseOptions` in `lib/main.dart`; replace with your web app config or use FlutterFire CLI for all platforms.

### 4. Run the app

```bash
# Mobile
flutter run

# Web
flutter run -d chrome

# Specific device
flutter run -d <device_id>
```

### 5. Build for release

```bash
# Android APK
flutter build apk

# iOS (on macOS with Xcode)
flutter build ios

# Web
flutter build web
```

## Project structure

```
lib/
├── main.dart              # App entry, Firebase init, role-based initial screen
├── controllers/           # GetX controllers (admin, home, login, tokens, graph, etc.)
├── screens/               # UI screens (login, home, admin, check patient, tokens, graph, web)
├── data/                  # Data binding
├── routes/                # App routes
└── values/                # Size config and shared values
```

## Default roles (email-based)

- **Admin:** `admin@patriatashareef.com` → Admin panel
- **Check patient:** `checkpatient@patriatashareef.com` → Check patient screen
- **Other users** → Home screen (token generation)

Configure these in `lib/main.dart` and your Firebase Auth users as needed.

## License

Private / All rights reserved. Use according to your organization’s policy.
