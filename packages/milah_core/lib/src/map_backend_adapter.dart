import 'map_dataset.dart';
import 'map_tile_catalog.dart';
abstract interface class MapBackendAdapter { String get id; String get displayName; Future<List<MapDataset>> listDatasets({int limit=50,int offset=0}); Future<MapTileCatalog> getTileCatalog(String datasetSlug); }
