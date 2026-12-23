import 'package:flutter_test/flutter_test.dart';

import 'package:trento_amodo/models/walking_route.dart';

void main() {
  group('WalkingRoute', () {
    final routeJson = <String, dynamic>{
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
          {
            'preference': 'Quieter',
            'share': 0.973,
            'dataCoverage': 1.0,
          },
        ],
        'warnings': [],
      },
    };

    test('parses route properties correctly', () {
      final route = WalkingRoute.fromJson(routeJson);

      expect(route.kind, 'Suggested');
      expect(route.suggested, isTrue);
      expect(route.focus, isNull);
      expect(route.lengthMeters, 961.4);
      expect(route.durationSeconds, 714);
      expect(route.ascentMeters, 10.0);
      expect(route.descentMeters, 5.0);
    });

    test('converts GeoJSON coordinates to LatLng correctly', () {
      final route = WalkingRoute.fromJson(routeJson);

      expect(route.coordinates.length, 2);
      expect(route.coordinates.first.latitude, 46.0721);
      expect(route.coordinates.first.longitude, 11.1154);
      expect(route.coordinates.last.latitude, 46.0679);
      expect(route.coordinates.last.longitude, 11.1211);
    });

    test('parses comparison with the fastest route', () {
      final route = WalkingRoute.fromJson(routeJson);

      expect(route.extraSeconds, 35);
      expect(route.extraMeters, 47.5);
    });

    test('parses preference assessments correctly', () {
      final route = WalkingRoute.fromJson(routeJson);

      expect(route.preferences.length, 2);
      expect(route.preferences.first.preference, 'Brighter');
      expect(route.preferences.first.share, 0.653);
      expect(route.preferences.first.dataCoverage, 1.0);
      expect(route.preferences.last.preference, 'Quieter');
      expect(route.preferences.last.share, 0.973);
    });

    test('handles an empty warnings list', () {
      final route = WalkingRoute.fromJson(routeJson);

      expect(route.warnings, isEmpty);
    });
  });
}