import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:trento_amodo/models/route_configuration.dart';
import 'package:trento_amodo/services/route_service.dart';

void main() {
  final configuration = RouteConfiguration(
    startingPoint: 'Piazza Dante, Trento',
    destination: 'Piazza Duomo, Trento',
    originLatitude: 46.0721,
    originLongitude: 11.1154,
    destinationLatitude: 46.0679,
    destinationLongitude: 11.1211,
    priority: 'Balanced',
    preferences: ['Brighter', 'Quieter'],
  );

  final routeResponse = {
    'type': 'FeatureCollection',
    'features': [
      {
        'type': 'Feature',
        'geometry': {
          'type': 'LineString',
          'coordinates': [
            [11.1154, 46.0721],
            [11.1211, 46.0679],
          ],
        },
        'properties': {
          'kind': 'Suggested',
          'focus': null,
          'suggested': true,
          'lengthMeters': 961.4,
          'durationSeconds': 714,
          'ascentMeters': 10.0,
          'descentMeters': 5.0,
          'comparedToFastest': {
            'extraSeconds': 35,
            'extraMeters': 47.5,
          },
          'preferences': [
            {
              'preference': 'Brighter',
              'share': 0.653,
              'dataCoverage': 1.0,
            },
          ],
          'warnings': [],
        },
      },
    ],
  };

  group('RouteService', () {
    test('sends the correct POST request and parses routes', () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/Routes');
        expect(
          request.headers['content-type'],
          contains('application/json'),
        );

        final body = jsonDecode(request.body);

        expect(body['origin']['latitude'], 46.0721);
        expect(body['origin']['longitude'], 11.1154);
        expect(body['destination']['latitude'], 46.0679);
        expect(body['destination']['longitude'], 11.1211);
        expect(body['priority'], 'Balanced');
        expect(body['preferences'], ['Brighter', 'Quieter']);

        return http.Response(
          jsonEncode(routeResponse),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final service = RouteService(client: client);
      addTearDown(service.close);

      final routes = await service.getRoutes(configuration);

      expect(routes.length, 1);
      expect(routes.first.kind, 'Suggested');
      expect(routes.first.suggested, isTrue);
      expect(routes.first.lengthMeters, 961.4);
    });

    test('handles missing coordinates', () async {
      final client = MockClient((request) async {
        fail('No request should be sent without coordinates.');
      });

      final service = RouteService(client: client);
      addTearDown(service.close);

      final invalidConfiguration = RouteConfiguration(
        startingPoint: 'Piazza Dante',
        destination: 'Piazza Duomo',
        priority: 'Balanced',
        preferences: [],
      );

      await expectLater(
        service.getRoutes(invalidConfiguration),
        throwsA(isA<RouteApiException>()),
      );
    });

    test('handles a route not found response', () async {
      final client = MockClient((request) async {
        return http.Response('', 404);
      });

      final service = RouteService(client: client);
      addTearDown(service.close);

      await expectLater(
        service.getRoutes(configuration),
        throwsA(isA<RouteApiException>()),
      );
    });

    test('handles a server error', () async {
      final client = MockClient((request) async {
        return http.Response('', 500);
      });

      final service = RouteService(client: client);
      addTearDown(service.close);

      await expectLater(
        service.getRoutes(configuration),
        throwsA(isA<RouteApiException>()),
      );
    });

    test('handles an invalid JSON response', () async {
      final client = MockClient((request) async {
        return http.Response('{}', 200);
      });

      final service = RouteService(client: client);
      addTearDown(service.close);

      await expectLater(
        service.getRoutes(configuration),
        throwsA(isA<FormatException>()),
      );
    });

    test('handles an empty route collection', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'type': 'FeatureCollection',
            'features': [],
          }),
          200,
        );
      });

      final service = RouteService(client: client);
      addTearDown(service.close);

      final routes = await service.getRoutes(configuration);

      expect(routes, isEmpty);
    });
  });
}