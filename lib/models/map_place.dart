import '../core/geo/geo_point.dart';

/// Provider-neutral place model. It deliberately contains no map SDK types.
class MapPlace {
  const MapPlace({
    required this.id,
    required this.name,
    required this.description,
    required this.position,
    this.category = 'Place',
  });

  final String id;
  final String name;
  final String description;
  final GeoPoint position;
  final String category;
}
