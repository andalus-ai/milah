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

For local development, point it at a local API only when reachable from the
device. Android emulators commonly use http://10.0.2.2:8080; iOS simulators can
usually use http://127.0.0.1:8080.

The adapter currently implements only endpoints present in Idrisi's API:
- GET /v1/catalog/datasets?limit=&offset=
- GET /v1/catalog/datasets/{dataset_slug}/tile-catalog

Tile URL paths are resolved against the configured gateway origin. Clients
must use catalog-approved tile source URLs; never hard-code Martin source names
or connect to Martin directly.

## Add another backend

Implement MapBackendAdapter, normalize its responses into Milah's plain Dart
domain models, and override mapBackendAdapterProvider in ProviderScope or a
feature scope. Examples:
- Google Places adapter using the Google Places API and an appropriately
  restricted key;
- OpenStreetMap adapter using a self-hosted Nominatim/Pelias endpoint or another
  compliant OSM service;
- an organization-specific geospatial API.

Provider-specific JSON, authentication headers, SDK classes, and URL conventions
stay inside the adapter. Do not add provider identifiers to MapPlace, GeoPoint,
or other domain entities unless they are genuine domain metadata.

## Renderer independence

The current Google Maps Flutter widget is a presentation renderer only. Keep
LatLng, GoogleMapController, markers, and camera APIs in presentation code.
Domain models use GeoPoint (WGS84) and regular Dart classes.

A separate renderer adapter can implement a normalized viewport, marker,
camera, and layer contract for MapLibre or flutter_map. Do not couple the
backend adapter to the renderer choice.

## Current Idrisi capability boundary

Idrisi currently exposes dataset catalog and tile-catalog discovery. Nearby
places, geocoding, routing, and feature-query APIs are described as planned in
Idrisi's API contract, not yet implemented. Milah must show unavailable states
for those capabilities rather than silently substituting demo or third-party
data.
