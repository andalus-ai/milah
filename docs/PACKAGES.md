# Milah package architecture

Milah is a Dart/Flutter workspace. The root app is the composition root; package dependencies point inward to stable contracts.

- milah_core: WGS84 models, normalized dataset/tile models, backend and renderer contracts.
- milah_design_system: shared design tokens and reusable Flutter UI.
- milah_adapter_idrisi: default Idrisi catalog and tile-catalog backend.
- milah_adapter_google_maps: Google Maps renderer implementation.
- milah_adapter_osm: OpenStreetMap raster tile integration via flutter_map.

Keep network protocols in backend adapters and SDK widgets/controllers in renderer adapters. Do not add Google/OSM SDK types to milah_core. Idrisi uses the public Iket gateway and remains the default backend; Google Maps and OSM are optional integrations.

This is the first extraction phase: the old root lib/ implementation remains temporarily. Next migrate root imports/providers to package exports, move theme/widgets into milah_design_system, then delete duplicate legacy files. OSM currently supplies a tile-layer component, not a full MapRendererAdapter implementation.
