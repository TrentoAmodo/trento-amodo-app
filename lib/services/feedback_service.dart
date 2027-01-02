import 'dart:convert';

import 'package:http/http.dart' as http;

enum FeedbackType {
  technicalProblem('Technical problem', 'TechnicalProblem'),
  suggestion('Suggestion', 'Suggestion');

  const FeedbackType(this.label, this.apiValue);
  final String label;
  final String apiValue;
}

/// Sends reports and suggestions to the backend (UC-08).
///
/// Expects `POST {baseUrl}/Feedback` with a JSON body
/// `{ "type": "TechnicalProblem" | "Suggestion", "description": "..." }`
/// answering with a 2xx status.
class FeedbackService {
  FeedbackService({
    http.Client? client,
    this.baseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://trento-amodo-api.briansivieri.com',
    ),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Future<void> submit({
    required FeedbackType type,
    required String description,
  }) async {
    final text = description.trim();
    if (text.isEmpty) {
      throw ArgumentError.value(description, 'description', 'Cannot be empty.');
    }

    final response = await _client
        .post(
          Uri.parse('$baseUrl/Feedback'),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'type': type.apiValue, 'description': text}),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw FeedbackException(
        'Feedback could not be sent (${response.statusCode}).',
      );
    }
  }

  void close() => _client.close();
}

class FeedbackException implements Exception {
  final String message;

  const FeedbackException(this.message);

  @override
  String toString() => message;
}
