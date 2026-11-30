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
    test('Location access is allowed with always permission', () {
    final service = LocationService();

    expect(
      service.isPermissionGranted(LocationPermission.always),
      isTrue,
    );
  });

  test('Location access is blocked when permanently denied', () {
    final service = LocationService();

    expect(
      service.isPermissionGranted(LocationPermission.deniedForever),
      isFalse,
    );
  });

  test('Location access is blocked when permission is unknown', () {
    final service = LocationService();

    expect(
      service.isPermissionGranted(LocationPermission.unableToDetermine),
      isFalse,
    );
  });
}