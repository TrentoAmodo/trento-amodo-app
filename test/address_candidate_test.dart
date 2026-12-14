import 'package:flutter_test/flutter_test.dart';
import 'package:trento_amodo/models/address_candidate.dart';

void main() {
  test('parses the address search fields and WGS84 coordinates', () {
    final candidate = AddressCandidate.fromJson({
      'label': 'Piazza C. Battisti 12, 38122 Trento',
      'latitude': 46.067,
      'longitude': 11.121,
      'matchType': 'Exact',
      'score': 1.0,
    });

    expect(candidate.label, 'Piazza C. Battisti 12, 38122 Trento');
    expect(candidate.latitude, 46.067);
    expect(candidate.longitude, 11.121);
    expect(candidate.matchType, 'Exact');
  });

  test('accepts short lat/lon coordinate names', () {
    final candidate = AddressCandidate.fromJson({
      'label': 'Via Roma 1, Trento',
      'lat': '46.07',
      'lon': '11.12',
    });

    expect(candidate.latitude, 46.07);
    expect(candidate.longitude, 11.12);
  });

  test('rejects candidates without coordinates', () {
    expect(
      () => AddressCandidate.fromJson({'label': 'Via Roma 1, Trento'}),
      throwsFormatException,
    );
  });
}
