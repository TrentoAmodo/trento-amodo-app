import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/address_candidate.dart';

class AddressService {
  AddressService({
    http.Client? client,
    this.baseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://trento-amodo-api.briansivieri.com',
    ),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Future<List<AddressCandidate>> search(String query, {int limit = 5}) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.length < 2) return const [];
    if (normalizedQuery.length > 200) {
      throw ArgumentError.value(query, 'query', 'Maximum length is 200.');
    }

    final uri = Uri.parse('$baseUrl/Addresses/search').replace(
      queryParameters: {'q': normalizedQuery, 'limit': '${limit.clamp(1, 20)}'},
    );
    final response = await _client.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw AddressApiException(
        'Address search is unavailable (${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) {
      throw const FormatException(
        'The /Addresses/search response must be a JSON array.',
      );
    }

    return decoded
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Invalid address item.');
          }
          return AddressCandidate.fromJson(item);
        })
        .toList(growable: false);
  }

  Future<AddressCandidate?> reverse(
    double latitude,
    double longitude, {
    double maxDistance = 100,
  }) async {
    final clampedDistance = maxDistance.clamp(1, 500);
    final formattedDistance = clampedDistance % 1 == 0
        ? '${clampedDistance.toInt()}'
        : '$clampedDistance';

    final uri = Uri.parse('$baseUrl/Addresses/reverse').replace(
      queryParameters: {
        'lat': '$latitude',
        'lon': '$longitude',
        'maxDistance': formattedDistance,
      },
    );
    final response = await _client.get(uri).timeout(const Duration(seconds: 8));

    if (response.statusCode == 404) return null;
    if (response.statusCode == 422) {
      throw const AddressApiException(
        'Your current location is outside the Trento area.',
        isOutsideServiceArea: true,
      );
    }
    if (response.statusCode != 200) {
      throw AddressApiException(
        'Could not look up your address (${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'The /Addresses/reverse response must be a JSON object.',
      );
    }

    final address = AddressCandidate.fromJson({
      ...decoded,
      'matchType': 'CurrentLocation',
    });
    return address;
  }

  void close() => _client.close();
}

class AddressApiException implements Exception {
  final String message;

  /// True when the coordinates are valid but outside the supported area.
  final bool isOutsideServiceArea;

  const AddressApiException(this.message, {this.isOutsideServiceArea = false});

  @override
  String toString() => message;
}
