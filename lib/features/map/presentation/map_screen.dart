import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../models/map_place.dart';
import '../../../providers/map_provider.dart';
import 'widgets/map_controls.dart';
import 'widgets/map_search_bar.dart';
import 'widgets/place_list_sheet.dart';
import 'widgets/place_preview_card.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  GoogleMapController? _mapController;

  static const LatLng _initialPosition = LatLng(-6.2000, 106.8167);

  Set<Marker> _buildMarkers(List<MapPlace> places, MapPlace? selectedPlace) {
    return places.map((place) {
      return Marker(
        markerId: MarkerId(place.id),
        position: place.position,
        infoWindow: InfoWindow(title: place.name, snippet: place.description),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          selectedPlace?.id == place.id
              ? BitmapDescriptor.hueGreen
              : BitmapDescriptor.hueRed,
        ),
        onTap: () => ref.read(mapControllerProvider.notifier).selectPlace(place),
      );
    }).toSet();
  }

  Future<void> _moveToPlace(MapPlace place) async {
    await _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: place.position, zoom: 16),
      ),
    );
    ref.read(mapControllerProvider.notifier).selectPlace(place);
  }

  Future<void> _showPlacesSheet(List<MapPlace> places) async {
    final place = await showModalBottomSheet<MapPlace>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) => PlaceListSheet(
        places: places,
        onPlaceSelected: (place) => Navigator.of(context).pop(place),
      ),
    );

    if (place != null && mounted) {
      await _moveToPlace(place);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mapState = ref.watch(mapControllerProvider);

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: _initialPosition,
              zoom: 12.5,
            ),
            mapType: mapState.mapType,
            markers: _buildMarkers(mapState.places, mapState.selectedPlace),
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            compassEnabled: true,
            onMapCreated: (controller) => _mapController = controller,
            onTap: (_) =>
                ref.read(mapControllerProvider.notifier).clearSelection(),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: MapSearchBar(
                onTap: () => _showPlacesSheet(mapState.places),
                onLayersTap: () =>
                    ref.read(mapControllerProvider.notifier).toggleMapType(),
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: mapState.selectedPlace == null ? 28 : 190,
            child: MapControls(
              onMyLocation: () => _mapController?.animateCamera(
                CameraUpdate.newCameraPosition(
                  const CameraPosition(target: _initialPosition, zoom: 14),
                ),
              ),
              onZoomIn: () => _mapController?.animateCamera(
                CameraUpdate.zoomIn(),
              ),
              onZoomOut: () => _mapController?.animateCamera(
                CameraUpdate.zoomOut(),
              ),
            ),
          ),
          if (mapState.selectedPlace case final place?)
            Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: PlacePreviewCard(
                place: place,
                onClose: () =>
                    ref.read(mapControllerProvider.notifier).clearSelection(),
                onDirections: () => _moveToPlace(place),
              ),
            ),
        ],
      ),
    );
  }
}