import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/adapters/map_backend_adapter.dart';
import '../../domain/models/map_dataset.dart';
import '../../domain/models/map_tile_catalog.dart';

/// Idrisi public API adapter. Martin remains an internal tile engine;
/// clients consume approved tile URLs returned by the catalog API.
class IdrisiMapAdapter implements MapBackendAdapter {
  IdrisiMapAdapter({
    required this.baseUri,
    http.Client? client,
    this.apiPrefix = '/v1',
    Map<String, String> headers = const {},
  }) : _client = client ?? http.Client(), _headers = Map.unmodifiable(headers);

  final Uri baseUri;
  final http.Client _client;
  final String apiPrefix;
  final Map<String, String> _headers;

  @override
  String get id => 'idrisi';
  @override
  String get displayName => 'Idrisi';

  Uri _endpoint(String path, [Map<String, String>? query]) {
    final prefix = apiPrefix.startsWith('/') ? apiPrefix : '/$apiPrefix';
    final suffix = path.startsWith('/') ? path : '/$path';
    final basePath = baseUri.path.endsWith('/')
        ? baseUri.path.substring(0, baseUri.path.length - 1)
        : baseUri.path;
    return baseUri.replace(path: '$basePath$prefix$suffix', queryParameters: query);
  }

  Future<dynamic> _getJson(Uri uri) async {
    final response = await _client.get(uri, headers: {'Accept': 'application/json', ..._headers});
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MapBackendException(
        statusCode: response.statusCode,
        message: 'Idrisi request failed (${response.statusCode}).',
        uri: uri,
      );
    }
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw MapBackendException(statusCode: response.statusCode, message: 'Idrisi returned invalid JSON.', uri: uri);
    }
  }

  @override
  Future<List<MapDataset>> listDatasets({int limit = 50, int offset = 0}) async {
    final payload = await _getJson(_endpoint('/catalog/datasets', {
      'limit': '${limit.clamp(1, 100)}',
      'offset': '${offset < 0 ? 0 : offset}',
    }));
    if (payload is! List) {
      throw const FormatException('Idrisi dataset response must be a JSON array.');
    }
    return payload.map((item) => MapDataset.fromJson(item as Map<String, dynamic>)).toList(growable: false);
  }

  @override
  Future<MapTileCatalog> getTileCatalog(String datasetSlug) async {
    final slug = Uri.encodeComponent(datasetSlug);
    final payload = await _getJson(_endpoint('/catalog/datasets/$slug/tile-catalog'));
    return MapTileCatalog.fromJson(payload as Map<String, dynamic>);
  }

  /// Resolve an Idrisi-relative URL against the configured public gateway.
  Uri resolveServiceUrl(String pathOrUrl) {
    final value = Uri.parse(pathOrUrl);
    return value.hasScheme ? value : baseUri.resolveUri(value);
  }

  void close() => _client.close();
}

class MapBackendException implements Exception {
  const MapBackendException({required this.statusCode, required this.message, required this.uri});
  final int statusCode;
  final String message;
  final Uri uri;
  @override
  String toString() => 'MapBackendException($statusCode): $message [$uri]';
}
