import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/map_place.dart';
import '../../../providers/map_provider.dart';
import '../domain/models/map_dataset.dart';
import 'renderers/map_renderer_adapter.dart';
import 'renderers/map_renderer_provider.dart';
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
  MapRenderController? _mapController;

  Future<void> _moveToPlace(MapPlace place) async {
    await _mapController?.moveTo(place.position, zoom: 16);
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
    final renderer = ref.watch(mapRendererAdapterProvider);

    return Scaffold(
      body: Stack(children: [
        renderer.buildMap(
          initialCenter: defaultMapCenter,
          initialZoom: 12.5,
          baseStyle: mapState.baseStyle,
          places: mapState.places,
          selectedPlace: mapState.selectedPlace,
          onPlaceSelected: ref.read(mapControllerProvider.notifier).selectPlace,
          onBackgroundTap: ref.read(mapControllerProvider.notifier).clearSelection,
          onReady: (controller) => _mapController = controller,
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
            onMyLocation: () => _mapController?.moveTo(defaultMapCenter, zoom: 14),
            onZoomIn: () => _mapController?.zoomIn(),
            onZoomOut: () => _mapController?.zoomOut(),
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
