# Milah

Milah is a provider-neutral Flutter mapping client built with Flutter and
flutter_riverpod. Idrisi is the default map data backend; renderer SDKs and
third-party map services are replaceable adapters.

## Architecture

- Plain Dart domain models use WGS84 coordinates and contain no map SDK types.
- MapBackendAdapter isolates service endpoints and provider-specific payloads.
- IdrisiMapAdapter is the default backend and consumes Idrisi catalog contracts.
- Riverpod providers make the backend replaceable at the composition boundary.
- Map rendering is a separate presentation concern. Google Maps is currently
  the included renderer; MapLibre/flutter_map can be added without changing
  domain models or service adapters.

See docs/MAP_BACKEND_ADAPTERS.md for the adapter contract and configuration.

## Configure Idrisi

Use the public Iket gateway URL (not the private Martin service):

    flutter run --dart-define=IDRISI_BASE_URL=https://your-iket-host/api/idrisi

For local emulators, configure the host address reachable from that device.
See docs/GOOGLE_MAPS_SETUP.md only if using the Google Maps renderer.
