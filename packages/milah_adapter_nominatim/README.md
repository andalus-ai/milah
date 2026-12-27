# milah_adapter_nominatim

OpenStreetMap Nominatim geocoding adapter for Milah.

## Usage

```dart
import 'package:milah_adapter_nominatim/milah_adapter_nominatim.dart';

final geocoder = NominatimGeocodingAdapter(
  userAgent: 'MilahExample/1.0 (contact: maps@example.org)',
);

final places = await geocoder.search(
  'Bogor',
  countryCode: 'id',
  language: 'id',
);

final address = await geocoder.reverse(
  places.first.location,
  language: 'id',
);

geocoder.close();
```

## Public service policy

The default endpoint is the community-operated public service at
`https://nominatim.openstreetmap.org/`. Applications using that endpoint must
follow the current
[Usage Policy](https://operations.osmfoundation.org/policies/nominatim/), including:

- An identifying User-Agent (or Referer) that identifies the application.
- No more than one request per second across the application.
- No client-side autocomplete against the public endpoint.
- Caching results where appropriate and providing attribution.
- Avoiding systematic or bulk geocoding.

This adapter does not implement a global rate limiter or persistent cache.
Applications with multiple clients, background jobs, or production traffic
should use a self-hosted or contracted Nominatim service and configure
`baseUri`. Do not assume the public service is an unrestricted production API.

## API

- `search(query, limit:, countryCode:, language:)` returns place matches.
- `reverse(GeoPoint, language:)` returns the nearest named place/address.
- `GeocodingResult` and `GeocodingAdapter` live in `milah_core`, so callers
  do not depend on Nominatim response types.
