import 'geo_point.dart';

/// A place returned by a geocoding provider.
class GeocodingResult {
  const GeocodingResult({
    required this.location,
    required this.displayName,
    this.providerId,
    this.category,
    this.type,
    this.address = const <String, String>{},
  });

  final GeoPoint location;
  final String displayName;
  final String? providerId;
  final String? category;
  final String? type;
  final Map<String, String> address;
}
