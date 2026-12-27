# Milah

A Google Maps-style Flutter application built with `google_maps_flutter` and `flutter_riverpod`, using regular Dart classes for models.

## Setup

1. Install Flutter (stable) and run `flutter pub get`.
2. Add a Google Maps Platform API key with Maps SDK for Android and Maps SDK for iOS enabled.
3. Android: add `com.google.android.geo.API_KEY` metadata to `android/app/src/main/AndroidManifest.xml`.
4. iOS: provide the key to `GMSServices.provideAPIKey(...)` in `ios/Runner/AppDelegate.swift`.
5. Run `flutter run`.

See `docs/GOOGLE_MAPS_SETUP.md` for platform configuration.
