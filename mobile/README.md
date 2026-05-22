# Flutter

* `flutter pub get` - Install dependencies
* `flutter run` - Run the app
* `flutter build apk --release` - Build release APK
* `flutter build ios --release` - Build release iOS

## GoRouter

* `go_router` - Declarative routing for Flutter
* Routes defined in `lib/core/routing/app_router.dart`

## State Management

* `flutter_bloc` - BLoC pattern implementation
* All BLoCs are provided at app level via `MultiBlocProvider`
* Dependency injection via `get_it`

## WebRTC

* `flutter_webrtc` - WebRTC implementation
* WebRTC service in `lib/features/call/data/webrtc/webrtc_service.dart`
* TURN credentials fetched from backend

## Firebase

* Firebase Core - Firebase initialization
* Firebase Messaging - Push notifications
* Firebase Analytics - Event tracking

## Architecture

```
lib/
├── main.dart              # App entry point
├── app.dart               # App widget
├── core/                  # Core utilities
│   ├── constants/         # App constants
│   ├── di/                # Dependency injection
│   ├── network/           # API client & socket client
│   ├── routing/           # GoRouter configuration
│   └── theme/             # App theme
├── features/              # Feature modules
│   ├── auth/              # Authentication
│   ├── call/              # WebRTC calling
│   ├── discovery/         # Expert discovery
│   ├── notifications/     # Push notifications
│   ├── profile/           # User profile
│   ├── reviews/           # Ratings & reviews
│   └── wallet/            # Wallet & billing
└── shared/                # Shared widgets & utils
```