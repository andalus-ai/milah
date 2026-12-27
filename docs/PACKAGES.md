# Milah package architecture

Milah is a Dart/Flutter workspace. The root application is the composition root; package dependencies point inward to stable contracts.

- `milah_core`: WGS84 models and backend/renderer contracts; no vendor SDKs.
- `milah_design_system`: shared semantic colors, spacing, radii, Material theme, and reusable controls.
- `milah_adapter_idrisi`: default Idrisi catalog and tile-catalog backend adapter.
- `milah_adapter_google_maps`: Google Maps renderer.
- `milah_adapter_osm`: OpenStreetMap renderer using `flutter_map`.

Backend adapters own service protocols and provider payloads. Renderer adapters own SDK widgets and camera controllers. The app selects renderer and backend independently through Riverpod. Idrisi remains the default backend; Google Maps is the default renderer. Override `mapRendererKindProvider` with `MapRendererKind.openStreetMap` to use OSM.

The root `lib/core/theme` and `lib/shared/widgets/app_icon_button.dart` files are compatibility exports only; implementations now live in `milah_design_system`. Keep future shared UI in that package.

OSM's public raster tile URL is suitable for light development use only. Follow the tile service usage policy and configure a suitable hosted or self-hosted provider for production.
