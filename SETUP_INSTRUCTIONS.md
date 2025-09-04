# Push Notification with TTS Setup

## Features Implemented
- Push notifications using Firebase Cloud Messaging (FCM)
- Text-to-Speech (TTS) announcement when notifications are received
- TTS automatically stops when notification is dismissed/tapped
- Manual TTS stop button

## Setup Steps

### 1. Firebase Project Setup
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or use existing one
3. Add Android/iOS app to your Firebase project
4. Download `google-services.json` (Android) and place in `android/app/`
5. Download `GoogleService-Info.plist` (iOS) and place in `ios/Runner/`

### 2. Update Firebase Configuration
Replace placeholder values in `lib/firebase_options.dart` with your actual Firebase project values:
- Get these values from your Firebase project settings
- Use FlutterFire CLI for automatic configuration: `flutterfire configure`

### 3. Install Dependencies
```bash
flutter pub get
```

### 4. Test the Implementation
1. Run the app: `flutter run`
2. Copy the FCM token displayed in the app
3. Send test notification using Firebase Console or your backend
4. Notification will appear and TTS will announce the message
5. Swipe to dismiss notification or tap it to stop TTS

## Key Files Created/Modified
- `lib/notification_service.dart` - Main notification and TTS service
- `lib/firebase_options.dart` - Firebase configuration
- `lib/main.dart` - App initialization and UI
- `android/app/src/main/AndroidManifest.xml` - Android permissions
- `pubspec.yaml` - Dependencies

## Dependencies Added
- `firebase_messaging: ^15.1.3` - Push notifications
- `firebase_core: ^3.8.0` - Firebase core
- `flutter_local_notifications: ^18.0.1` - Local notifications
- `flutter_tts: ^4.2.0` - Text-to-Speech

## Usage
The app automatically handles:
- Notification reception and display
- TTS announcement of notification content
- TTS stopping when notification is dismissed or tapped
- Manual TTS control via the "Stop TTS" button