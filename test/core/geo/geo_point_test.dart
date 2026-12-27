import 'package:flutter_test/flutter_test.dart';
import 'package:milah/core/geo/geo_point.dart';

void main() {
  test('serializes GeoJSON coordinates in longitude-latitude order', () {
    const point = GeoPoint(latitude: -6.2, longitude: 106.8);
    expect(point.toGeoJsonCoordinates(), [106.8, -6.2]);
  });

  test('parses GeoJSON coordinates into named latitude and longitude', () {
    final point = GeoPoint.fromGeoJsonCoordinates([106.8, -6.2]);
    expect(point.latitude, -6.2);
    expect(point.longitude, 106.8);
  });
}
