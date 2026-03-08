# Questionnaire - Modern Survey Application

A premium, responsive Flutter application designed for answering questionnaires with a focus on a robust offline-first architecture, performance, and best practices.

## 🚀 Key Features

- **Offline First**: A resilient triple-layered fallback strategy (Cloud -> Hive Cache -> Local Asset) ensures your questionnaires are always available.
- **Immediate Local Persistence**: Submissions are saved locally to Hive instantly, providing offline reliability before syncing to the cloud.
- **Firebase Integration**: Remote synchronization with Cloud Firestore for questionnaires and user submissions, alongside Firebase Authentication.
- **Advanced State Management**: Powered by GetX for predictable, scalable state handling and reactive UI updates.
- **Clean Architecture & SOLID**: Separation of concerns into Data, Repository, and Presentation layers using dependency injection for high maintainability.
- **Geolocation**: Automatically captures and records the user's GPS coordinates (`geolocator`) upon submission.
- **Privacy First**: Secure local data purge upon user logout to ensure a clean state and user privacy.
- **Rich UI**: Interactive forms, smooth animations, and a polished user experience.

## 🛠 Tech Stack

- **Framework**: Flutter
- **State Management & DI**: `get` (GetX)
- **Local Database (Cache)**: `hive`, `hive_flutter`
- **Cloud Database & Auth**: `firebase_core`, `firebase_auth`, `cloud_firestore`
- **Networking & Sensors**: `connectivity_plus`, `geolocator`

## 📦 Installation

### Prerequisites

- Flutter SDK (3.38.5)
- Android Studio / VS Code
- Firebase Project configured for Android

### Setup Steps

1.  **Clone the repository**:
    ```bash
    git clone <your-repo-url>
    cd questionnaire
    ```
2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```
3.  **Run the application**:
    ```bash
    flutter run
    ```

## 📱 Building the APK

To generate a release APK for Android, run the following command in the project root:

```bash
flutter build apk --release
```

The generated APK will be located at:
`build/app/outputs/flutter-apk/app-release.apk`

_Note: For Android App Bundles (recommended for Google Play Store), run `flutter build appbundle` instead._

## 📖 Usage Instructions

- **Authentication**: Register with a new email/password or login to access the questionnaires.
- **Taking a Questionnaire**: From the Home screen, tap any available questionnaire. Answer all required questions to proceed.
- **Submitting**: Tap submit when finished. Your location is logged and attached to the submission. If offline, the submission is saved locally and will sync automatically in the background when the network returns.
- **Profile & History**: Tap the Profile icon on the Home screen to view a complete offline-ready history of your past submissions.
- **Logging Out**: Tap the logout button in your Profile to safely purge all local user data and return to the login screen.

## 🔮 Future Scope

- **Push Notifications**: Notify users when new questionnaires are available.
- **Media Attachments**: Support for image or audio attachments in questionnaire responses.
- **Admin Dashboard**: In-app graphical representations of questionnaire results for administrators.

---
