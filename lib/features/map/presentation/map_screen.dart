import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/geo/geo_point.dart';
import '../../../models/map_place.dart';
import '../../../providers/map_provider.dart';
import '../domain/models/map_dataset.dart';
import 'widgets/map_controls.dart';
import 'widgets/map_datasets_sheet.dart';
import 'widgets/map_search_bar.dart';
import 'widgets/map_tile_catalog_sheet.dart';
import 'widgets/place_preview_card.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});
  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  GoogleMapController? _mapController;
  static LatLng _toLatLng(GeoPoint point) => LatLng(point.latitude, point.longitude);

  Set<Marker> _buildMarkers(List<MapPlace> places, MapPlace? selectedPlace) {
    return places.map((place) => Marker(
      markerId: MarkerId(place.id),
      position: _toLatLng(place.position),
      infoWindow: InfoWindow(title: place.name, snippet: place.description),
      icon: BitmapDescriptor.defaultMarkerWithHue(
        selectedPlace?.id == place.id ? BitmapDescriptor.hueGreen : BitmapDescriptor.hueRed,
      ),
      onTap: () => ref.read(mapControllerProvider.notifier).selectPlace(place),
    )).toSet();
  }

  Future<void> _moveToPlace(MapPlace place) async {
    await _mapController?.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: _toLatLng(place.position), zoom: 16),
    ));
    ref.read(mapControllerProvider.notifier).selectPlace(place);
  }

  Future<void> _showDatasets() async {
    final dataset = await showModalBottomSheet<MapDataset>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const MapDatasetsSheet(),
    );
    if (dataset == null || !mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => MapTileCatalogSheet(dataset: dataset),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mapState = ref.watch(mapControllerProvider);
    final initialCenter = _toLatLng(defaultMapCenter);
    return Scaffold(
      body: Stack(children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(target: initialCenter, zoom: 12.5),
          mapType: mapState.baseStyle == MapBaseStyle.standard ? MapType.normal : MapType.satellite,
          markers: _buildMarkers(mapState.places, mapState.selectedPlace),
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          compassEnabled: true,
          onMapCreated: (controller) => _mapController = controller,
          onTap: (_) => ref.read(mapControllerProvider.notifier).clearSelection(),
        ),
        SafeArea(child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: MapSearchBar(
            onTap: _showDatasets,
            onLayersTap: () => ref.read(mapControllerProvider.notifier).toggleBaseStyle(),
          ),
        )),
        Positioned(
          right: 16,
          bottom: mapState.selectedPlace == null ? 28 : 190,
          child: MapControls(
            onMyLocation: () => _mapController?.animateCamera(CameraUpdate.newCameraPosition(
              CameraPosition(target: initialCenter, zoom: 14),
            )),
            onZoomIn: () => _mapController?.animateCamera(CameraUpdate.zoomIn()),
            onZoomOut: () => _mapController?.animateCamera(CameraUpdate.zoomOut()),
          ),
        ),
        if (mapState.selectedPlace case final place?)
          Positioned(left: 16, right: 16, bottom: 20, child: PlacePreviewCard(
            place: place,
            onClose: () => ref.read(mapControllerProvider.notifier).clearSelection(),
            onDirections: () => _moveToPlace(place),
          )),
      ]),
    );
  }
}
