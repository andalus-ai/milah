import 'package:google_maps_flutter/google_maps_flutter.dart';

/// A regular Dart model representing a place displayed on the map.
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
  final LatLng position;
  final String category;
}
