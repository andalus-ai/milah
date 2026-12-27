import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../../domain/adapters/map_backend_adapter.dart';
import '../../domain/models/map_dataset.dart';
import '../../domain/models/map_tile_catalog.dart';
import '../adapters/idrisi_map_adapter.dart';

/// Configure with --dart-define=IDRISI_BASE_URL=https://your-iket-host/api/idrisi.
/// Use the public Iket gateway URL, never a private Martin or PostGIS address.
const idrisiBaseUrl = String.fromEnvironment(
  'IDRISI_BASE_URL',
  defaultValue: 'http://127.0.0.1:8080',
);

final mapHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final idrisiBaseUriProvider = Provider<Uri>((ref) => Uri.parse(idrisiBaseUrl));

/// Idrisi is the default backend. Override this provider to inject another
/// implementation without changing domain models, state, or presentation.
final mapBackendAdapterProvider = Provider<MapBackendAdapter>((ref) {
  return IdrisiMapAdapter(
    baseUri: ref.watch(idrisiBaseUriProvider),
    client: ref.watch(mapHttpClientProvider),
  );
});

final mapDatasetsProvider = FutureProvider<List<MapDataset>>((ref) {
  return ref.watch(mapBackendAdapterProvider).listDatasets();
});

final mapTileCatalogProvider = FutureProvider.family<MapTileCatalog, String>((ref, slug) {
  return ref.watch(mapBackendAdapterProvider).getTileCatalog(slug);
});
