import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/route_configuration.dart';
import '../models/walking_route.dart';

class RouteService {
  RouteService({
    http.Client? client,
    this.baseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://trento-amodo-api.briansivieri.com',
    ),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Future<List<WalkingRoute>> getRoutes(
    RouteConfiguration configuration,
  ) async {
    if (configuration.originLatitude == null ||
        configuration.originLongitude == null ||
        configuration.destinationLatitude == null ||
        configuration.destinationLongitude == null) {
      throw const RouteApiException(
        'Please select a valid starting point and destination.',
      );
    }

    final uri = Uri.parse('$baseUrl/Routes');

    final requestBody = {
      'origin': {
        'latitude': configuration.originLatitude,
        'longitude': configuration.originLongitude,
      },
      'destination': {
        'latitude': configuration.destinationLatitude,
        'longitude': configuration.destinationLongitude,
      },
      'priority': configuration.priority,
      'preferences': configuration.preferences,
    };

    final http.Response response;

    try {
      response = await _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 30));
    } on TimeoutException {
      throw const RouteApiException(
        'Route calculation timed out. Please try again.',
      );
    } on http.ClientException {
      throw const RouteApiException(
        'Unable to connect to the route service.',
      );
    }

    if (response.statusCode == 400) {
      throw const RouteApiException(
        'Invalid route request.',
      );
    }

    if (response.statusCode == 404) {
      throw const RouteApiException(
        'No walking route could be found.',
      );
    }

    if (response.statusCode == 422) {
      throw const RouteApiException(
        'The selected route could not be calculated.',
      );
    }

    if (response.statusCode != 200) {
      throw RouteApiException(
        'Route calculation is unavailable (${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(
      utf8.decode(response.bodyBytes),
    );

    if (decoded is! Map<String, dynamic> ||
        decoded['features'] is! List) {
      throw const FormatException(
        'Invalid route response.',
      );
    }

    return (decoded['features'] as List)
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException(
              'Invalid route feature.',
            );
          }

          return WalkingRoute.fromJson(item);
        })
        .toList(growable: false);
  }

  void close() => _client.close();
}

class RouteApiException implements Exception {
  final String message;

  const RouteApiException(this.message);

  @override
  String toString() => message;
}