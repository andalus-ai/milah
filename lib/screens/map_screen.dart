import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/map_place.dart';
import '../providers/map_provider.dart';
import 'package:milah_core/milah_core.dart';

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
        position: LatLng(place.position.latitude, place.position.longitude),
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
            mapType: mapState.baseStyle == MapBaseStyle.satellite
                ? MapType.satellite
                : MapType.normal,
            markers: _buildMarkers(mapState.places, mapState.selectedPlace),
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            compassEnabled: true,
            onMapCreated: (controller) => _mapController = controller,
            onTap: (_) => ref.read(mapControllerProvider.notifier).clearSelection(),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Material(
                elevation: 5,
                borderRadius: BorderRadius.circular(16),
                child: TextField(
                  readOnly: true,
                  onTap: () => _showPlacesSheet(context, mapState.places),
                  decoration: InputDecoration(
                    hintText: 'Search places in Milah',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: 'Map layers',
                      icon: const Icon(Icons.layers_outlined),
                      onPressed: () => ref
                          .read(mapControllerProvider.notifier)
                          .toggleBaseStyle(),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: mapState.selectedPlace == null ? 28 : 174,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'my-location',
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                  onPressed: () => _mapController?.animateCamera(
                    CameraUpdate.newCameraPosition(
                      const CameraPosition(target: _initialPosition, zoom: 14),
                    ),
                  ),
                  child: const Icon(Icons.my_location),
                ),
                const SizedBox(height: 12),
                FloatingActionButton.small(
                  heroTag: 'zoom-in',
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                  onPressed: () => _mapController?.animateCamera(
                    CameraUpdate.zoomIn(),
                  ),
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          if (mapState.selectedPlace case final place?)
            _PlaceCard(
              place: place,
              onClose: () =>
                  ref.read(mapControllerProvider.notifier).clearSelection(),
              onDirections: () => _moveToPlace(place),
            ),
        ],
      ),
    );
  }

  void _showPlacesSheet(BuildContext context, List<MapPlace> places) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Text(
                'Explore places',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
            for (final place in places)
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.place_outlined)),
                title: Text(place.name),
                subtitle: Text(place.description),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _moveToPlace(place);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({
    required this.place,
    required this.onClose,
    required this.onDirections,
  });

  final MapPlace place;
  final VoidCallback onClose;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 20,
      child: Card(
        elevation: 8,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      place.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: onClose,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Text(place.description),
              const SizedBox(height: 12),
              Row(
                children: [
                  Chip(label: Text(place.category)),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: onDirections,
                    icon: const Icon(Icons.directions),
                    label: const Text('Go to place'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
