import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/geo/geo_point.dart';
import '../../../../models/map_place.dart';
import '../../domain/models/map_base_style.dart';
import 'map_renderer_adapter.dart';

/// Google Maps SDK implementation of Milah's renderer contract.
class GoogleMapsRendererAdapter implements MapRendererAdapter {
  const GoogleMapsRendererAdapter();

  static LatLng _toLatLng(GeoPoint point) => LatLng(point.latitude, point.longitude);

  @override
  Widget buildMap({
    required GeoPoint initialCenter,
    required double initialZoom,
    required MapBaseStyle baseStyle,
    required List<MapPlace> places,
    required MapPlace? selectedPlace,
    required ValueChanged<MapPlace> onPlaceSelected,
    required VoidCallback onBackgroundTap,
    required ValueChanged<MapRenderController> onReady,
  }) {
    final markers = places.map((place) => Marker(
      markerId: MarkerId(place.id),
      position: _toLatLng(place.position),
      infoWindow: InfoWindow(title: place.name, snippet: place.description),
      icon: BitmapDescriptor.defaultMarkerWithHue(
        selectedPlace?.id == place.id ? BitmapDescriptor.hueGreen : BitmapDescriptor.hueRed,
      ),
      onTap: () => onPlaceSelected(place),
    )).toSet();

    return GoogleMap(
      initialCameraPosition: CameraPosition(target: _toLatLng(initialCenter), zoom: initialZoom),
      mapType: baseStyle == MapBaseStyle.standard ? MapType.normal : MapType.satellite,
      markers: markers,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      compassEnabled: true,
      onMapCreated: (controller) => onReady(_GoogleMapRenderController(controller)),
      onTap: (_) => onBackgroundTap(),
    );
  }
}

class _GoogleMapRenderController implements MapRenderController {
  _GoogleMapRenderController(this._controller);
  final GoogleMapController _controller;

  @override
  Future<void> moveTo(GeoPoint target, {double zoom = 14}) async {
    await _controller.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(target: LatLng(target.latitude, target.longitude), zoom: zoom),
    ));
  }

  @override
  Future<void> zoomIn() async {
    await _controller.animateCamera(CameraUpdate.zoomIn());
  }

  @override
  Future<void> zoomOut() async {
    await _controller.animateCamera(CameraUpdate.zoomOut());
  }
}
