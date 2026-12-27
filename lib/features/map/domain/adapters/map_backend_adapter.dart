import '../models/map_dataset.dart';
import '../models/map_tile_catalog.dart';

/// Contract for map data services. SDK-specific types never cross this boundary.
///
/// Implement this contract for Google Places, an OpenStreetMap/Nominatim
/// deployment, or another organization's map API.
abstract class MapBackendAdapter {
  String get id;
  String get displayName;
  Future<List<MapDataset>> listDatasets({int limit = 50, int offset = 0});
  Future<MapTileCatalog> getTileCatalog(String datasetSlug);
}
