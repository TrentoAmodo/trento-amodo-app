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
        'Ricerca indirizzi non disponibile (${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) {
      throw const FormatException(
        'La risposta /Addresses/search deve essere un array JSON.',
      );
    }

    return decoded
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Elemento indirizzo non valido.');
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
        'La posizione rilevata è fuori dal territorio di Trento.',
      );
    }
    if (response.statusCode != 200) {
      throw AddressApiException(
        'Indirizzo della posizione non disponibile (${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'La risposta /Addresses/reverse deve essere un oggetto JSON.',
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
  const AddressApiException(this.message);

  @override
  String toString() => message;
}
