class RouteConfiguration {
  final String startingPoint;
  final String destination;
  final String priority;
  final List<String> preferences;

  RouteConfiguration({
    required this.startingPoint,
    required this.destination,
    required this.priority,
    required List<String> preferences,
  }) : preferences = List.unmodifiable(preferences);
}