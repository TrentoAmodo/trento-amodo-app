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
        'comparedToFastest': {'extraSeconds': 35, 'extraMeters': 47.5},
        'preferences': [
          {'preference': 'Brighter', 'share': 0.653, 'dataCoverage': 1.0},
          {'preference': 'Quieter', 'share': 0.973, 'dataCoverage': 1.0},
        ],
        'warnings': [],
      },
    };

    final segmentJson = <String, dynamic>{
      'kind': 'Street',
      'name': 'Via Pozzo',
      'lengthMeters': 150.5,
      'durationSeconds': 112,
      'ascentMeters': 2.5,
      'descentMeters': 0.5,
    };

    Map<String, dynamic> routeWithSegments(
      List<Map<String, dynamic>> segments,
    ) {
      return {
        ...routeJson,
        'properties': {
          ...routeJson['properties'] as Map<String, dynamic>,
          'segments': segments,
        },
      };
    }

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

    test('parses route segments in the correct order', () {
      final route = WalkingRoute.fromJson(
        routeWithSegments([
          segmentJson,
          {...segmentJson, 'kind': 'Path', 'name': 'Via Torre Vanga'},
          {...segmentJson, 'kind': 'Steps', 'name': null},
        ]),
      );

      expect(route.segments.length, 3);

      expect(route.segments[0].kind, 'Street');
      expect(route.segments[0].name, 'Via Pozzo');

      expect(route.segments[1].kind, 'Path');
      expect(route.segments[1].name, 'Via Torre Vanga');

      expect(route.segments[2].kind, 'Steps');
      expect(route.segments[2].name, isNull);
    });

    test('handles an empty segments list', () {
      final route = WalkingRoute.fromJson(routeWithSegments([]));

      expect(route.segments, isEmpty);
    });

    test('handles missing segments', () {
      final route = WalkingRoute.fromJson(routeJson);

      expect(route.segments, isEmpty);
    });
  });

  group('RouteSegment', () {
    test('parses segment properties correctly', () {
      final segment = RouteSegment.fromJson({
        'kind': 'Street',
        'name': 'Via Pozzo',
        'lengthMeters': 150.5,
        'durationSeconds': 112,
        'ascentMeters': 2.5,
        'descentMeters': 0.5,
      });

      expect(segment.kind, 'Street');
      expect(segment.name, 'Via Pozzo');
      expect(segment.lengthMeters, 150.5);
      expect(segment.durationSeconds, 112);
      expect(segment.ascentMeters, 2.5);
      expect(segment.descentMeters, 0.5);
    });

    test('supports segments without a street name', () {
      final segment = RouteSegment.fromJson({
        'kind': 'Path',
        'name': null,
        'lengthMeters': 80,
        'durationSeconds': 60,
        'ascentMeters': 0,
        'descentMeters': 1,
      });

      expect(segment.kind, 'Path');
      expect(segment.name, isNull);
      expect(segment.lengthMeters, 80.0);
      expect(segment.durationSeconds, 60.0);
      expect(segment.ascentMeters, 0.0);
      expect(segment.descentMeters, 1.0);
    });
  });
}
