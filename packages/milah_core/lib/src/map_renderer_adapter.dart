import 'package:flutter/widgets.dart';
import 'geo_point.dart'; import 'map_base_style.dart'; import 'map_place.dart';
abstract interface class MapRenderController { Future<void> moveTo(GeoPoint target,{double zoom=14}); Future<void> zoomIn(); Future<void> zoomOut(); }
abstract interface class MapRendererAdapter { Widget buildMap({required GeoPoint initialCenter,required double initialZoom,required MapBaseStyle baseStyle,required List<MapPlace> places,required MapPlace? selectedPlace,required ValueChanged<MapPlace> onPlaceSelected,required VoidCallback onBackgroundTap,required ValueChanged<MapRenderController> onReady}); }
