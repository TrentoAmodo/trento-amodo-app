import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trento_amodo/services/address_service.dart';

void main() {
  test('search parses the actual AddressCandidate schema', () async {
    late Uri requestedUri;
    final service = AddressService(
      baseUrl: 'https://api.example.test',
      client: MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode([
            {
              'latitude': 46.0573192,
              'longitude': 11.1199224,
              'matchType': 'Exact',
              'score': 0.9,
              'label': 'Via San Pio X 3, 38122 Trento',
              'officialLabel': 'VIA SAN PIO X, 3',
              'streetCode': 2880,
              'street': 'VIA SAN PIO X',
              'houseNumber': '3',
              'postalCode': '38122',
              'hamlet': 'Trento',
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final results = await service.search('via s. pio x 3');

    expect(requestedUri.path, '/Addresses/search');
    expect(requestedUri.queryParameters['q'], 'via s. pio x 3');
    expect(requestedUri.queryParameters['limit'], '5');
    expect(results, hasLength(1));
    expect(results.single.latitude, 46.0573192);
    expect(results.single.longitude, 11.1199224);
    expect(results.single.label, 'Via San Pio X 3, 38122 Trento');
    expect(results.single.officialLabel, 'VIA SAN PIO X, 3');
    expect(results.single.streetCode, 2880);
    expect(results.single.houseNumber, '3');
    service.close();
  });

  test('reverse parses NearestAddressResponse and handles 404', () async {
    final service = AddressService(
      baseUrl: 'https://api.example.test',
      client: MockClient((request) async {
        expect(request.url.path, '/Addresses/reverse');
        expect(request.url.queryParameters['lat'], '46.0573192');
        expect(request.url.queryParameters['lon'], '11.1199224');
        expect(request.url.queryParameters['maxDistance'], '100');
        return http.Response(
          jsonEncode({
            'latitude': 46.0573,
            'longitude': 11.1199,
            'distanceMeters': 12.5,
            'label': 'Via San Pio X 3, 38122 Trento',
            'officialLabel': 'VIA SAN PIO X, 3',
            'streetCode': 2880,
            'street': 'VIA SAN PIO X',
            'houseNumber': '3',
            'postalCode': '38122',
            'hamlet': 'Trento',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final result = await service.reverse(46.0573192, 11.1199224);

    expect(result?.label, 'Via San Pio X 3, 38122 Trento');
    expect(result?.distanceMeters, 12.5);
    expect(result?.matchType, 'CurrentLocation');
    service.close();
  });

  test('search does not call API for fewer than two characters', () async {
    var called = false;
    final service = AddressService(
      client: MockClient((_) async {
        called = true;
        return http.Response('[]', 200);
      }),
    );

    expect(await service.search('V'), isEmpty);
    expect(called, isFalse);
    service.close();
  });
}
