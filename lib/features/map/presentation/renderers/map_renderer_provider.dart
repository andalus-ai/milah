import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:milah_core/milah_core.dart';
import 'package:milah_adapter_google_maps/milah_adapter_google_maps.dart';
import 'package:milah_adapter_osm/milah_adapter_osm.dart';
enum MapRendererKind { googleMaps, openStreetMap }
final mapRendererKindProvider=Provider<MapRendererKind>((ref)=>MapRendererKind.googleMaps);
final mapRendererAdapterProvider=Provider<MapRendererAdapter>((ref){switch(ref.watch(mapRendererKindProvider)){case MapRendererKind.googleMaps:return const GoogleMapsRendererAdapter();case MapRendererKind.openStreetMap:return const OsmRendererAdapter(userAgentPackageName:'com.andalusai.milah');}});
