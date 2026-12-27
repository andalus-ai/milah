# Milah map backend and renderer architecture

Milah is provider-neutral. Product/domain code must not depend on Google Maps,
OpenStreetMap, MapLibre, Martin, Nominatim, or another vendor/engine SDK.

## Two independent extension points

1. **Map backend adapter** retrieves map-domain data and service metadata:
   datasets, layers, tile catalogs, places, geocoding, routing, and so on.
2. **Map renderer adapter** displays normalized map state using a rendering
   SDK such as Google Maps, MapLibre, flutter_map/OpenStreetMap tiles, or another
   renderer.

A backend is not a renderer. Idrisi can serve catalog metadata and vector tiles
while MapLibre renders those tiles. A Google Maps renderer may display Google
basemaps while Milah still uses Idrisi for its catalog or organization-owned
spatial data.

## Default backend: Idrisi

The Riverpod mapBackendAdapterProvider defaults to IdrisiMapAdapter.
Configure the public Iket gateway origin with:

    flutter run --dart-define=IDRISI_BASE_URL=https://your-iket-host/api/idrisi

The configured URL is the public API prefix. Iket maps
/api/idrisi/v1 to the private Idrisi API and /api/idrisi/tiles to Martin.
Never point a client at a private Martin or PostGIS listener.

For local development, point it at a local API only when reachable from the
device. Android emulators commonly use http://10.0.2.2:8080; iOS simulators can
usually use http://127.0.0.1:8080.

The Idrisi adapter currently implements only endpoints present in Idrisi:
- GET /v1/catalog/datasets?limit=&offset=
- GET /v1/catalog/datasets/{dataset_slug}/tile-catalog

Tile URL paths are resolved against the configured gateway origin. Clients
must use catalog-approved tile source URLs; never hard-code Martin source names
or connect to Martin directly.

## Add another backend

Implement MapBackendAdapter, normalize its responses into Milah's plain Dart
domain models, and override mapBackendAdapterProvider in ProviderScope or a
feature scope. Examples include:
- Google Places or another Google Maps Platform service adapter;
- an OpenStreetMap adapter using a self-hosted Nominatim/Pelias endpoint or
  another compliant OSM service;
- an organization-specific geospatial API.

Provider-specific JSON, authentication headers, SDK classes, and URL conventions
stay inside the adapter. Keep provider-specific credentials out of source
control. Do not add provider identifiers to MapPlace, GeoPoint, or other domain
entities unless they are genuine domain metadata.

## Renderer adapters

MapScreen depends only on MapRendererAdapter and MapRenderController. The
included GoogleMapsRendererAdapter is the current default renderer and is
registered through mapRendererAdapterProvider.

To add MapLibre or flutter_map/OpenStreetMap rendering:
1. Implement MapRendererAdapter and MapRenderController using that SDK.
2. Convert normalized GeoPoint and MapPlace values inside the renderer only.
3. Override mapRendererAdapterProvider at the application composition root.
4. Leave MapBackendAdapter and the domain models unchanged.

This makes backend and renderer choices independent. For example:
- Idrisi backend + MapLibre renderer (recommended path for Idrisi MVT tiles);
- Idrisi backend + Google Maps renderer (Google basemap with Idrisi catalog);
- OSM/Nominatim backend + flutter_map renderer;
- another backend + another renderer.

## Current Idrisi capability boundary

Idrisi currently exposes dataset catalog and tile-catalog discovery. Nearby
places, geocoding, routing, and feature-query APIs are described as planned in
Idrisi's API contract, not yet implemented. Milah must show unavailable states
for those capabilities rather than silently substituting demo or third-party
data.

The tile catalog UI currently displays published layer metadata and approved
tile URLs. The current Google renderer does not draw Idrisi MVT layers; a
MapLibre renderer adapter is the next renderer implementation needed to display
those vector tiles directly.
