class RouteConfiguration {
  final String startingPoint;
  final String destination;
  final double? originLatitude;
  final double? originLongitude;
  final double? destinationLatitude;
  final double? destinationLongitude;
  final String priority;
  final List<String> preferences;

  RouteConfiguration({
    required this.startingPoint,
    required this.destination,
    this.originLatitude,
    this.originLongitude,
    this.destinationLatitude,
    this.destinationLongitude,
    required this.priority,
    required List<String> preferences,
  }) : preferences = List.unmodifiable(preferences);
}
