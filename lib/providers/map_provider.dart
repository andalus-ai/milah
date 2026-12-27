import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/geo/geo_point.dart';
import '../models/map_place.dart';

enum MapBaseStyle { standard, satellite }

/// Immutable, renderer-independent map interaction state.
class MapViewState {
  const MapViewState({
    this.places = const [],
    this.selectedPlace,
    this.baseStyle = MapBaseStyle.standard,
  });

  final List<MapPlace> places;
  final MapPlace? selectedPlace;
  final MapBaseStyle baseStyle;

  MapViewState copyWith({
    List<MapPlace>? places,
    MapPlace? selectedPlace,
    bool clearSelection = false,
    MapBaseStyle? baseStyle,
  }) {
    return MapViewState(
      places: places ?? this.places,
      selectedPlace: clearSelection ? null : (selectedPlace ?? this.selectedPlace),
      baseStyle: baseStyle ?? this.baseStyle,
    );
  }
}

/// Riverpod controller owns normalized map UI state, not SDK controllers.
class MapController extends StateNotifier<MapViewState> {
  MapController() : super(const MapViewState());

  void selectPlace(MapPlace place) {
    state = state.copyWith(selectedPlace: place);
  }

  void clearSelection() {
    state = state.copyWith(clearSelection: true);
  }

  void setPlaces(List<MapPlace> places) {
    state = state.copyWith(places: List.unmodifiable(places), clearSelection: true);
  }

  void toggleBaseStyle() {
    state = state.copyWith(
      baseStyle: state.baseStyle == MapBaseStyle.standard
          ? MapBaseStyle.satellite
          : MapBaseStyle.standard,
    );
  }
}

final mapControllerProvider = StateNotifierProvider<MapController, MapViewState>((ref) {
  return MapController();
});

/// Neutral sample coordinate for initial camera placement in the renderer.
const defaultMapCenter = GeoPoint(latitude: -6.2, longitude: 106.8167);
