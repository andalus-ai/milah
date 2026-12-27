# Google Maps setup

Milah uses the official Flutter plugin `google_maps_flutter`. A valid Google Maps Platform API key is required; keys are intentionally not committed to this repository.

## 1. Google Cloud

1. Create or select a Google Cloud project.
2. Enable billing for the project.
3. Enable **Maps SDK for Android** and **Maps SDK for iOS**.
4. Create separate restricted API keys for Android and iOS. Restrict each key to the appropriate app identifier.

## 2. Android

In `android/app/src/main/AndroidManifest.xml`, add the following inside the `<application>` element:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_ANDROID_MAPS_API_KEY" />
```

Ensure the Android application has internet permission (normally included by the Flutter template):

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

## 3. iOS

In `ios/Runner/AppDelegate.swift`, import GoogleMaps and provide the iOS key before returning from application launch:

```swift
import GoogleMaps

GMSServices.provideAPIKey("YOUR_IOS_MAPS_API_KEY")
```

Keep API keys out of source control. For production, inject them through your CI/CD secret configuration.

## 4. Run

```sh
flutter pub get
flutter run
```

## Included sample

The first screen opens over Jakarta and demonstrates map rendering, sample place markers, marker selection, a place search sheet, map-type switching, camera movement, and a selected-place card. Replace the sample places in `lib/providers/map_provider.dart` with your API-backed data when ready.

## Architecture

- `MapPlace`: regular immutable Dart class model.
- `MapViewState`: regular immutable state class.
- `MapController`: Riverpod StateNotifier that owns map UI state.
- `MapScreen`: Google Maps UI and user interactions.
