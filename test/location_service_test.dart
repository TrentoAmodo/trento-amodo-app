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
    test('Returns true when the user grants location permission', () async {
    final service = LocationService(
      permissionRequester: () async => LocationPermission.whileInUse,
    );

    final result = await service.requestPermission();

    expect(result, isTrue);
  });

  test('Returns false when the user denies location permission', () async {
    final service = LocationService(
      permissionRequester: () async => LocationPermission.denied,
    );

    final result = await service.requestPermission();

    expect(result, isFalse);
  });
    test('Returns false when permission request fails', () async {
    final service = LocationService(
      permissionRequester: () async {
        throw Exception('Permission request failed');
      },
    );

    final result = await service.requestPermission();

    expect(result, isFalse);
  });

  test('Waits for the user decision when the request returns early', () async {
    final answers = [
      LocationPermission.denied,
      LocationPermission.denied,
      LocationPermission.whileInUse,
    ];
    final service = LocationService(
      permissionRequester: () async => LocationPermission.denied,
      permissionChecker: () async => answers.removeAt(0),
      awaitPermissionDecision: true,
      decisionPollInterval: const Duration(milliseconds: 1),
    );

    expect(await service.requestPermission(), isTrue);
  });

  test('Stops waiting as soon as the user refuses', () async {
    final service = LocationService(
      permissionRequester: () async => LocationPermission.denied,
      permissionChecker: () async => LocationPermission.deniedForever,
      awaitPermissionDecision: true,
      decisionPollInterval: const Duration(milliseconds: 1),
    );

    expect(await service.requestPermission(), isFalse);
  });

  test('Retries once when the first position read fails', () async {
    var calls = 0;
    final service = LocationService(
      serviceEnabledChecker: () async => true,
      permissionChecker: () async => LocationPermission.whileInUse,
      retryDelay: Duration.zero,
      positionProvider: () async {
        calls++;
        if (calls == 1) throw Exception('No fix yet');
        return Position(
          longitude: 11.12,
          latitude: 46.07,
          timestamp: DateTime(2026),
          accuracy: 10,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        );
      },
    );

    final position = await service.getCurrentPosition();

    expect(calls, 2);
    expect(position?.latitude, 46.07);
  });

  test('Keeps retrying while the permission is not active yet', () async {
    var calls = 0;
    final service = LocationService(
      serviceEnabledChecker: () async => true,
      permissionChecker: () async => LocationPermission.whileInUse,
      retryDelay: Duration.zero,
      positionProvider: () async {
        calls++;
        if (calls <= 5) {
          throw const PermissionDeniedException('Not active yet');
        }
        return Position(
          longitude: 11.12,
          latitude: 46.07,
          timestamp: DateTime(2026),
          accuracy: 10,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        );
      },
    );

    final position = await service.getCurrentPosition();

    expect(calls, 6);
    expect(position, isNotNull);
  });

  test('Gives up when the permission error never goes away', () async {
    var calls = 0;
    final service = LocationService(
      serviceEnabledChecker: () async => true,
      permissionChecker: () async => LocationPermission.whileInUse,
      retryDelay: Duration.zero,
      permissionRetryAttempts: 3,
      positionProvider: () async {
        calls++;
        throw const PermissionDeniedException('Denied');
      },
    );

    expect(await service.getCurrentPosition(), isNull);
    expect(calls, 4);
  });
}
