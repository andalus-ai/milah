/// Renderer-independent WGS84 coordinate (latitude/longitude in degrees).
/// GeoJSON serialization uses [longitude, latitude] order.
class GeoPoint {
  const GeoPoint({required this.latitude, required this.longitude});
  final double latitude;
  final double longitude;
  List<double> toGeoJsonCoordinates() => [longitude, latitude];

  factory GeoPoint.fromGeoJsonCoordinates(List<dynamic> coordinates) {
    if (coordinates.length < 2) {
      throw const FormatException('A coordinate requires longitude and latitude.');
    }
    return GeoPoint(
      longitude: (coordinates[0] as num).toDouble(),
      latitude: (coordinates[1] as num).toDouble(),
    );
  }
}
