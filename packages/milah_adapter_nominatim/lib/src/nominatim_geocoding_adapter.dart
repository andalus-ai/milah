import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:milah_core/milah_core.dart';

/// Nominatim implementation of Milah's provider-neutral geocoding contract.
///
/// The public Nominatim service requires an identifying User-Agent. Applications
/// using the shared public service must also comply with its usage policy,
/// including the one-request-per-second limit and restrictions on autocomplete.
class NominatimGeocodingAdapter implements GeocodingAdapter {
  NominatimGeocodingAdapter({
    required String userAgent,
    Uri? baseUri,
    http.Client? client,
    this.email,
    this.defaultLanguage,
  })  : _baseUri = baseUri ?? Uri.parse('https://nominatim.openstreetmap.org/'),
        _client = client ?? http.Client(),
        _headers = <String, String>{
          'Accept': 'application/json',
          'User-Agent': userAgent,
        } {
    if (userAgent.trim().isEmpty) {
      throw ArgumentError.value(userAgent, 'userAgent', 'Must not be empty.');
    }
  }

  final Uri _baseUri;
  final http.Client _client;
  final Map<String, String> _headers;

  /// Optional contact email, sent as the Nominatim email parameter.
  final String? email;

  /// Optional language used when a request does not specify one.
  final String? defaultLanguage;

  @override
  String get id => 'nominatim';

  @override
  String get displayName => 'OpenStreetMap Nominatim';

  Uri _endpoint(String path, [Map<String, String>? parameters]) {
    final basePath =
        _baseUri.path.endsWith('/') ? _baseUri.path : '${_baseUri.path}/';
    final uri = _baseUri.replace(path: '${basePath}${path}');
    final query = <String, String>{
      if (email != null && email!.isNotEmpty) 'email': email!,
      ...?parameters,
    };
    return uri.replace(queryParameters: query.isEmpty ? null : query);
  }

  String? _language(String? language) => language ?? defaultLanguage;

  Map<String, String> _requestHeaders(String? language) => <String, String>{
        ..._headers,
        if (_language(language) != null)
          'Accept-Language': _language(language)!,
      };

  Future<dynamic> _getJson(Uri uri, {String? language}) async {
    final response = await _client.get(
      uri,
      headers: _requestHeaders(language),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw NominatimException(
        statusCode: response.statusCode,
        message: 'Nominatim request failed (${response.statusCode}).',
        uri: uri,
      );
    }
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw NominatimException(
        statusCode: response.statusCode,
        message: 'Nominatim returned invalid JSON.',
        uri: uri,
      );
    }
  }

  GeocodingResult _parseResult(Map<String, dynamic> json) {
    final latitude = double.tryParse(json['lat']?.toString() ?? '');
    final longitude = double.tryParse(json['lon']?.toString() ?? '');
    if (latitude == null || longitude == null) {
      throw const FormatException('Nominatim result has invalid coordinates.');
    }

    final rawAddress = json['address'];
    final address = <String, String>{};
    if (rawAddress is Map) {
      for (final entry in rawAddress.entries) {
        if (entry.value != null) {
          address[entry.key.toString()] = entry.value.toString();
        }
      }
    }

    return GeocodingResult(
      location: GeoPoint(latitude: latitude, longitude: longitude),
      displayName: json['display_name']?.toString() ?? '',
      providerId: json['place_id']?.toString(),
      category: json['class']?.toString() ?? json['category']?.toString(),
      type: json['type']?.toString(),
      address: Map<String, String>.unmodifiable(address),
    );
  }

  @override
  Future<List<GeocodingResult>> search(
    String query, {
    int limit = 10,
    String? countryCode,
    String? language,
  }) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) {
      return const <GeocodingResult>[];
    }
    final parameters = <String, String>{
      'q': normalizedQuery,
      'format': 'jsonv2',
      'addressdetails': '1',
      'limit': '${limit.clamp(1, 40)}',
      if (countryCode != null && countryCode.isNotEmpty)
        'countrycodes': countryCode.toLowerCase(),
    };
    final payload = await _getJson(
      _endpoint('search', parameters),
      language: language,
    );
    if (payload is! List) {
      throw const FormatException('Expected Nominatim search array.');
    }
    return payload
        .map((item) => _parseResult(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<GeocodingResult> reverse(
    GeoPoint location, {
    String? language,
  }) async {
    final payload = await _getJson(
      _endpoint('reverse', <String, String>{
        'format': 'jsonv2',
        'lat': location.latitude.toString(),
        'lon': location.longitude.toString(),
        'addressdetails': '1',
      }),
      language: language,
    );
    if (payload is! Map<String, dynamic>) {
      throw const FormatException('Expected Nominatim reverse result object.');
    }
    return _parseResult(payload);
  }

  void close() => _client.close();
}

class NominatimException implements Exception {
  const NominatimException({
    required this.statusCode,
    required this.message,
    required this.uri,
  });

  final int statusCode;
  final String message;
  final Uri uri;

  @override
  String toString() => 'NominatimException($statusCode): $message [$uri]';
}
