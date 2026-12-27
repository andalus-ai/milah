# Google Maps renderer setup

Google Maps is currently the included presentation renderer. It is not Milah's
default map data backend. Idrisi remains the default backend, and the renderer
can be replaced independently by a MapLibre or flutter_map adapter.

A valid Google Maps Platform API key is required only when using this renderer.

## 1. Google Cloud

1. Create or select a Google Cloud project.
2. Enable billing for the project.
3. Enable Maps SDK for Android and Maps SDK for iOS.
4. Create separate restricted API keys for Android and iOS. Restrict each key
   to the appropriate app identifier.

## 2. Android

In android/app/src/main/AndroidManifest.xml, add this inside the application
element:

    <meta-data
        android:name="com.google.android.geo.API_KEY"
        android:value="YOUR_ANDROID_MAPS_API_KEY" />

Ensure the Android application has internet permission.

## 3. iOS

In ios/Runner/AppDelegate.swift, import GoogleMaps and provide the key during
application launch:

    import GoogleMaps
    GMSServices.provideAPIKey("YOUR_IOS_MAPS_API_KEY")

Keep API keys out of source control. Inject them through CI/CD secrets.

## 4. Run

    flutter pub get
    flutter run --dart-define=IDRISI_BASE_URL=https://your-iket-host/api/idrisi

## Architecture

- GoogleMap, LatLng, markers, and GoogleMapController stay in presentation code.
- Domain coordinates use the plain Dart GeoPoint model (WGS84).
- IdrisiMapAdapter is the default backend adapter and reads the catalog API.
- See MAP_BACKEND_ADAPTERS.md for service adapter and renderer boundaries.
