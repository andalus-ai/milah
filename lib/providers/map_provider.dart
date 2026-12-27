import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/map_place.dart';

/// Immutable view state for the map screen.
class MapViewState {
  const MapViewState({
    required this.places,
    this.selectedPlace,
    this.mapType = MapType.normal,
  });

  final List<MapPlace> places;
  final MapPlace? selectedPlace;
  final MapType mapType;

  MapViewState copyWith({
    List<MapPlace>? places,
    MapPlace? selectedPlace,
    bool clearSelection = false,
    MapType? mapType,
  }) {
    return MapViewState(
      places: places ?? this.places,
      selectedPlace: clearSelection ? null : (selectedPlace ?? this.selectedPlace),
      mapType: mapType ?? this.mapType,
    );
  }
}

/// Riverpod controller for map interactions and selected-place state.
class MapController extends StateNotifier<MapViewState> {
  MapController()
      : super(
          const MapViewState(
            places: [
              MapPlace(
                id: 'monas',
                name: 'Monas',
                description: 'National Monument, Central Jakarta',
                category: 'Landmark',
                position: LatLng(-6.1754, 106.8272),
              ),
              MapPlace(
                id: 'kota-tua',
                name: 'Kota Tua Jakarta',
                description: 'Historic old town area',
                category: 'Attraction',
                position: LatLng(-6.1352, 106.8133),
              ),
              MapPlace(
                id: 'gbk',
                name: 'Gelora Bung Karno',
                description: 'Sports complex, Senayan',
                category: 'Sports',
                position: LatLng(-6.2186, 106.8025),
              ),
              MapPlace(
                id: 'bundaran-hi',
                name: 'Bundaran HI',
                description: 'Hotel Indonesia roundabout',
                category: 'Landmark',
                position: LatLng(-6.1950, 106.8230),
              ),
            ],
          ),
        );

  void selectPlace(MapPlace place) {
    state = state.copyWith(selectedPlace: place);
  }

  void clearSelection() {
    state = state.copyWith(clearSelection: true);
  }

  void toggleMapType() {
    state = state.copyWith(
      mapType: state.mapType == MapType.normal ? MapType.satellite : MapType.normal,
    );
  }
}

final mapControllerProvider =
    StateNotifierProvider<MapController, MapViewState>((ref) {
  return MapController();
});
