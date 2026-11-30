import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:trento_amodo/services/location_service.dart';

void main() {
  test('Location access is allowed when permission is granted', () {
    final service = LocationService();

    expect(
      service.isPermissionGranted(LocationPermission.whileInUse),
      isTrue,
    );
  });

  test('Location access is blocked when permission is denied', () {
    final service = LocationService();

    expect(
      service.isPermissionGranted(LocationPermission.denied),
      isFalse,
    );
  });
}