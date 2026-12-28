# Milah package architecture

Milah is a Dart/Flutter workspace. The root application is the composition root; package dependencies point inward to stable contracts.

- `milah_core`: WGS84 models and backend, renderer, and geocoding contracts; no vendor SDKs.
- `milah_design_system`: shared semantic colors, spacing, radii, Material theme, and reusable controls.
- `milah_adapter_idrisi`: default Idrisi catalog and tile-catalog backend adapter.
- `milah_adapter_google_maps`: Google Maps renderer.
- `milah_adapter_osm`: OpenStreetMap renderer using `flutter_map`.
- `milah_adapter_nominatim`: Nominatim place search and reverse geocoding.

Backend, geocoding, and renderer adapters own their respective service protocols and provider payloads. Renderer adapters own SDK widgets and camera controllers. The app selects backend and renderer independently through Riverpod. Idrisi remains the default backend; Google Maps is the default renderer. Override `mapRendererKindProvider` with `MapRendererKind.openStreetMap` to use OSM.

The root `lib/core/theme` and `lib/shared/widgets/app_icon_button.dart` files are compatibility exports only; implementations now live in `milah_design_system`. Keep future shared UI in that package.

OSM's public raster tile URL is suitable for light development use only. Follow the tile service usage policy and configure a suitable hosted or self-hosted provider for production.

The Nominatim adapter defaults to the public OpenStreetMap service. Its usage policy requires an identifying User-Agent, a maximum of one request per second across the application, and prohibits client-side autocomplete on the public endpoint. The adapter deliberately does not pretend to enforce global rate limiting or caching; applications with production traffic should use a suitably provisioned service.
