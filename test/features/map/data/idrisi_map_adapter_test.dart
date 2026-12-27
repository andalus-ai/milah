import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:milah/features/map/data/adapters/idrisi_map_adapter.dart';

void main() {
  group('IdrisiMapAdapter', () {
    test('loads dataset summaries from Idrisi catalog contract', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/gateway/v1/catalog/datasets');
        expect(request.url.queryParameters['limit'], '50');
        return http.Response(jsonEncode([{
          'id': 'dataset-1',
          'slug': 'bandung-osm',
          'name': 'Bandung OpenStreetMap',
          'description': 'OSM pilot',
          'domain': 'roads',
          'status': 'published',
          'created_at': '2026-01-01T00:00:00Z',
          'updated_at': '2026-01-01T00:00:00Z',
        }]), 200);
      });
      final adapter = IdrisiMapAdapter(baseUri: Uri.parse('https://maps.example.test/gateway'), client: client);
      final datasets = await adapter.listDatasets();
      expect(datasets.single.slug, 'bandung-osm');
      expect(datasets.single.name, 'Bandung OpenStreetMap');
    });

    test('loads tile catalog and preserves approved tile URLs', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/gateway/v1/catalog/datasets/bandung-osm/tile-catalog');
        return http.Response(jsonEncode({
          'dataset_id': 'dataset-1',
          'dataset_slug': 'bandung-osm',
          'dataset_name': 'Bandung OpenStreetMap',
          'domain': 'roads',
          'version': 'ingest-123',
          'published_at': '2026-01-01T00:00:00Z',
          'feature_count': 123,
          'source_checksum': 'sha256:abc',
          'attribution': '© OpenStreetMap contributors',
          'tilejson_base': '/api/idrisi/tiles',
          'sources': [{
            'layer_id': 'layer-1',
            'layer_slug': 'roads',
            'name': 'Roads',
            'chart_domain': 'roads',
            'geometry_type': 'LineString',
            'min_zoom': 0,
            'max_zoom': 14,
            'tile_source': 'osm_roads',
            'tilejson_url': '/api/idrisi/tiles/osm_roads',
            'attribution': '© OpenStreetMap contributors',
            'style': {},
          }],
        }), 200);
      });
      final adapter = IdrisiMapAdapter(baseUri: Uri.parse('https://maps.example.test/gateway'), client: client);
      final catalog = await adapter.getTileCatalog('bandung-osm');
      expect(catalog.version, 'ingest-123');
      expect(catalog.sources.single.tileSource, 'osm_roads');
      expect(
        adapter.resolveServiceUrl(catalog.sources.single.tileJsonUrl).toString(),
        'https://maps.example.test/api/idrisi/tiles/osm_roads',
      );
    });

    test('returns typed errors for non-success responses', () async {
      final adapter = IdrisiMapAdapter(
        baseUri: Uri.parse('https://maps.example.test'),
        client: MockClient((_) async => http.Response('not found', 404)),
      );
      await expectLater(adapter.listDatasets(), throwsA(isA<MapBackendException>()));
    });
  });
}
