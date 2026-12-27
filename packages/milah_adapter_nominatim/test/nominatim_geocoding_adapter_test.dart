import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:milah_adapter_nominatim/milah_adapter_nominatim.dart';
import 'package:milah_core/milah_core.dart';
import 'package:test/test.dart';

void main() {
  group('NominatimGeocodingAdapter', () {
    test('search maps provider data to core geocoding results', () async {
      late Uri requestedUri;
      late Map<String, String> requestedHeaders;
      final client = MockClient((request) async {
        requestedUri = request.url;
        requestedHeaders = request.headers;
        return http.Response(
          jsonEncode(<Map<String, Object>>[
            <String, Object>{
              'place_id': 123,
              'lat': '-6.5971',
              'lon': '106.8060',
              'display_name': 'Bogor, West Java, Indonesia',
              'class': 'place',
              'type': 'city',
              'address': <String, String>{
                'city': 'Bogor',
                'state': 'West Java',
                'country': 'Indonesia',
              },
            },
          ]),
          200,
        );
      });
      final adapter = NominatimGeocodingAdapter(
        userAgent: 'MilahTests/1.0 (test@example.org)',
        client: client,
        defaultLanguage: 'id',
      );

      final results = await adapter.search(
        'Bogor',
        countryCode: 'id',
        limit: 5,
      );

      expect(results, hasLength(1));
      expect(results.single, isA<GeocodingResult>());
      expect(results.single.location.latitude, -6.5971);
      expect(results.single.location.longitude, 106.8060);
      expect(results.single.displayName, 'Bogor, West Java, Indonesia');
      expect(results.single.providerId, '123');
      expect(results.single.address['city'], 'Bogor');
      expect(requestedUri.path, '/search');
      expect(requestedUri.queryParameters['countrycodes'], 'id');
      expect(requestedUri.queryParameters['limit'], '5');
      expect(requestedHeaders['User-Agent'], contains('MilahTests'));
      expect(requestedHeaders['Accept-Language'], 'id');
      adapter.close();
    });

    test('reverse geocoding sends coordinates and parses response', () async {
      late Uri requestedUri;
      final client = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode(<String, Object>{
            'lat': '-6.6',
            'lon': '106.8',
            'display_name': 'Bogor, Indonesia',
            'address': <String, String>{'city': 'Bogor'},
          }),
          200,
        );
      });
      final adapter = NominatimGeocodingAdapter(
        userAgent: 'MilahTests/1.0',
        client: client,
      );

      final result = await adapter.reverse(
        const GeoPoint(latitude: -6.6, longitude: 106.8),
      );

      expect(result.displayName, 'Bogor, Indonesia');
      expect(requestedUri.path, '/reverse');
      expect(requestedUri.queryParameters['lat'], '-6.6');
      expect(requestedUri.queryParameters['lon'], '106.8');
      adapter.close();
    });

    test('empty query returns without making a request', () async {
      var requestCount = 0;
      final adapter = NominatimGeocodingAdapter(
        userAgent: 'MilahTests/1.0',
        client: MockClient((_) async {
          requestCount++;
          return http.Response('[]', 200);
        }),
      );

      expect(await adapter.search('  '), isEmpty);
      expect(requestCount, 0);
      adapter.close();
    });

    test('non-success response throws a typed exception', () async {
      final adapter = NominatimGeocodingAdapter(
        userAgent: 'MilahTests/1.0',
        client: MockClient(
          (_) async => http.Response('rate limited', 429),
        ),
      );

      await expectLater(
        adapter.search('Bogor'),
        throwsA(
          isA<NominatimException>().having(
            (error) => error.statusCode,
            'statusCode',
            429,
          ),
        ),
      );
      adapter.close();
    });
  });
}
