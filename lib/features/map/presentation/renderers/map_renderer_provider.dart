import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'google_maps_renderer_adapter.dart';
import 'map_renderer_adapter.dart';

/// The renderer is replaceable independently from the map service backend.
final mapRendererAdapterProvider = Provider<MapRendererAdapter>((ref) {
  return const GoogleMapsRendererAdapter();
});
