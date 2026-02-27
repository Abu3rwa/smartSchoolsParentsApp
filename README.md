# mobile

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Push Notification Setup

This app now auto-registers parent devices for push notifications using Firebase Messaging.

Required setup:

1. Add `google-services.json` to `mobile/android/app/`.
2. Add `GoogleService-Info.plist` to the iOS Runner target.
3. Run `flutter pub get` in `mobile/`.
4. Ensure backend has `FCM_SERVER_KEY` (or `FIREBASE_SERVER_KEY`) configured.
