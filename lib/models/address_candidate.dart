class AddressCandidate {
  final String label;
  final String? officialLabel;
  final double latitude;
  final double longitude;
  final String matchType;
  final double? score;
  final int? streetCode;
  final String? street;
  final String? houseNumber;
  final String? postalCode;
  final String? hamlet;
  final double? distanceMeters;

  const AddressCandidate({
    required this.label,
    required this.latitude,
    required this.longitude,
    this.officialLabel,
    this.matchType = '',
    this.score,
    this.streetCode,
    this.street,
    this.houseNumber,
    this.postalCode,
    this.hamlet,
    this.distanceMeters,
  });

  factory AddressCandidate.fromJson(Map<String, dynamic> json) {
    final latitude = _number(json['latitude']) ?? _number(json['lat']);
    final longitude = _number(json['longitude']) ?? _number(json['lon']);
    if (latitude == null || longitude == null) {
      throw const FormatException(
        'Address response must contain latitude and longitude.',
      );
    }

    final officialLabel = _string(json['officialLabel']);
    final label = _string(json['label']) ?? officialLabel;
    final street = _string(json['street']);
    final houseNumber = _string(json['houseNumber']);
    final postalCode = _string(json['postalCode']);
    final hamlet = _string(json['hamlet']);

    return AddressCandidate(
      label:
          label ??
          [
            if (street != null)
              '$street${houseNumber == null ? '' : ' $houseNumber'}',
            ?postalCode,
            ?hamlet,
            'Trento',
          ].join(', '),
      officialLabel: officialLabel,
      latitude: latitude,
      longitude: longitude,
      matchType: _string(json['matchType']) ?? '',
      score: _number(json['score']),
      streetCode: json['streetCode'] is int
          ? json['streetCode'] as int
          : int.tryParse('${json['streetCode'] ?? ''}'),
      street: street,
      houseNumber: houseNumber,
      postalCode: postalCode,
      hamlet: hamlet,
      distanceMeters: _number(json['distanceMeters']),
    );
  }

  static String? _string(dynamic value) => value?.toString();

  static double? _number(dynamic value) {
    if (value is num) return value.toDouble();
    return value is String ? double.tryParse(value) : null;
  }
}
