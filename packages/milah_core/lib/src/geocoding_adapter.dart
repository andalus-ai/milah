import 'geo_point.dart';
import 'geocoding_result.dart';

/// Provider-neutral place search and reverse-geocoding contract.
abstract interface class GeocodingAdapter {
  String get id;
  String get displayName;

  Future<List<GeocodingResult>> search(
    String query, {
    int limit = 10,
    String? countryCode,
    String? language,
  });

  Future<GeocodingResult> reverse(
    GeoPoint location, {
    String? language,
  });
}
