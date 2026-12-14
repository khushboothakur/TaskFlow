# Smart Task Manager

A Flutter task management application powered by **Firebase Authentication** and **Cloud Firestore** for real-time personal task tracking.

## Download APK

- **Direct Download**: [Download TaskFlow.apk](https://github.com/khushboothakur/smart-task-manager/raw/main/releases/TaskFlow.apk)
- **Repository File**: [`releases/TaskFlow.apk`](./releases/TaskFlow.apk)

## Features

- **Firebase Authentication**: Sign up and log in with email and password, with automatic auth state routing (`AuthScreen` ↔ `NavigationScreen`).
- **Real-Time Task Management**: Add, edit, complete/uncomplete, and delete tasks synced per user in Cloud Firestore (`users/{uid}/tasks`).
- **Home Dashboard**:
  - Personalized welcome header
  - Daily progress bar with completion percentage
  - Overview summary cards (**Total**, **Pending**, **Done**)
- **Bottom Navigation**:
  - **Home**: Dashboard and task list
  - **Tasks** & **Insights**: Placeholder tabs for upcoming filter/analytics views
  - **Account**: Profile card, edit display name (**Personal Information**), **Security** (email verification status & password reset email), **Notifications** toggles, and **Logout**

## Tech Stack

- **Framework**: Flutter (Material 3, Dart SDK `^3.13.5`)
- **Backend / Services**:
  - `firebase_core`
  - `firebase_auth`
  - `cloud_firestore`

## Project Structure

```text
lib/
├── firebase_options.dart
├── main.dart
├── screens/
│   ├── auth_screen.dart
│   ├── home_screen.dart
│   └── navigation_screen.dart
└── widgets/
    └── task_card.dart
releases/
└── TaskFlow.apk
```

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/khushboothakur/smart-task-manager.git
   cd smart_task_manager
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Ensure `lib/firebase_options.dart` and platform config files (such as `android/app/google-services.json`) are configured for your Firebase project, or run `flutterfire configure`.
   - Enable **Email/Password** sign-in in Firebase Authentication and create a **Cloud Firestore** database.

4. **Run the app**
   ```bash
   flutter run
   ```
