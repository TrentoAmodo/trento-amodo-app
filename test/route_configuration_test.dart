import 'package:flutter_test/flutter_test.dart';
import 'package:trento_amodo/models/route_configuration.dart';

void main() {
  test('Route configuration stores route details and preferences', () {
    final configuration = RouteConfiguration(
      startingPoint: 'Trento Station',
      destination: 'Piazza Duomo',
      priority: 'Comfort',
      preferences: ['Brighter', 'Shadier'],
    );

    expect(configuration.startingPoint, 'Trento Station');
    expect(configuration.destination, 'Piazza Duomo');
    expect(configuration.priority, 'Comfort');
    expect(configuration.preferences, ['Brighter', 'Shadier']);
  });

  test('Route configuration supports empty preferences', () {
    final configuration = RouteConfiguration(
      startingPoint: 'Trento Station',
      destination: 'Piazza Duomo',
      priority: 'Balanced',
      preferences: [],
    );

    expect(configuration.preferences, isEmpty);
  });
}