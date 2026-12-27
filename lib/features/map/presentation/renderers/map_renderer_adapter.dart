import 'package:flutter/widgets.dart';

import '../../../../core/geo/geo_point.dart';
import '../../../../models/map_place.dart';
import '../../domain/models/map_base_style.dart';

/// Renderer-neutral camera controls exposed to presentation widgets.
abstract class MapRenderController {
  Future<void> moveTo(GeoPoint target, {double zoom = 14});
  Future<void> zoomIn();
  Future<void> zoomOut();
}

/// Rendering SDK boundary. Implement this for Google Maps, MapLibre,
/// flutter_map/OpenStreetMap tiles, or another compatible renderer.
abstract class MapRendererAdapter {
  Widget buildMap({
    required GeoPoint initialCenter,
    required double initialZoom,
    required MapBaseStyle baseStyle,
    required List<MapPlace> places,
    required MapPlace? selectedPlace,
    required ValueChanged<MapPlace> onPlaceSelected,
    required VoidCallback onBackgroundTap,
    required ValueChanged<MapRenderController> onReady,
  });
}
