import 'package:latlong2/latlong.dart';

class WalkingRoute {
  final String kind;
  final String? focus;
  final bool suggested;
  final List<LatLng> coordinates;
  final double lengthMeters;
  final double durationSeconds;
  final double ascentMeters;
  final double descentMeters;
  final double extraSeconds;
  final double extraMeters;
  final List<RoutePreferenceAssessment> preferences;
  final List<String> warnings;

  const WalkingRoute({
    required this.kind,
    this.focus,
    required this.suggested,
    required this.coordinates,
    required this.lengthMeters,
    required this.durationSeconds,
    required this.ascentMeters,
    required this.descentMeters,
    required this.extraSeconds,
    required this.extraMeters,
    required this.preferences,
    required this.warnings,
  });

  factory WalkingRoute.fromJson(Map<String, dynamic> json) {
    final geometry = json['geometry'] as Map<String, dynamic>;
    final properties = json['properties'] as Map<String, dynamic>;
    final comparison =
        properties['comparedToFastest'] as Map<String, dynamic>;

    return WalkingRoute(
      kind: properties['kind'] as String,
      focus: properties['focus'] as String?,
      suggested: properties['suggested'] as bool,
      coordinates: (geometry['coordinates'] as List).map((point) {
        final coordinate = point as List;

        return LatLng(
          (coordinate[1] as num).toDouble(),
          (coordinate[0] as num).toDouble(),
        );
      }).toList(growable: false),
      lengthMeters: (properties['lengthMeters'] as num).toDouble(),
      durationSeconds: (properties['durationSeconds'] as num).toDouble(),
      ascentMeters: (properties['ascentMeters'] as num).toDouble(),
      descentMeters: (properties['descentMeters'] as num).toDouble(),
      extraSeconds: (comparison['extraSeconds'] as num).toDouble(),
      extraMeters: (comparison['extraMeters'] as num).toDouble(),
      preferences: (properties['preferences'] as List)
          .map(
            (item) => RoutePreferenceAssessment.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(growable: false),
      warnings: List<String>.from(properties['warnings'] as List),
    );
  }
}

class RoutePreferenceAssessment {
  final String preference;
  final double share;
  final double dataCoverage;

  const RoutePreferenceAssessment({
    required this.preference,
    required this.share,
    required this.dataCoverage,
  });

  factory RoutePreferenceAssessment.fromJson(
    Map<String, dynamic> json,
  ) {
    return RoutePreferenceAssessment(
      preference: json['preference'] as String,
      share: (json['share'] as num).toDouble(),
      dataCoverage: (json['dataCoverage'] as num).toDouble(),
    );
  }
}