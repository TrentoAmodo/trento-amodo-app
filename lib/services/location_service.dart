import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  LocationService({
    Future<LocationPermission> Function()? permissionRequester,
    Future<LocationPermission> Function()? permissionChecker,
    Future<Position> Function()? positionProvider,
    Future<bool> Function()? serviceEnabledChecker,
    bool? awaitPermissionDecision,
    this.decisionPollInterval = const Duration(milliseconds: 400),
    this.decisionTimeout = const Duration(seconds: 60),
    this.retryDelay = const Duration(seconds: 1),
    this.permissionRetryAttempts = 12,
  }) : _permissionRequester =
           permissionRequester ?? Geolocator.requestPermission,
       _permissionChecker = permissionChecker ?? Geolocator.checkPermission,
       _positionProvider = positionProvider ?? _defaultPositionProvider,
       _serviceEnabledChecker =
           serviceEnabledChecker ?? Geolocator.isLocationServiceEnabled,
       // On macOS the permission request returns while the system dialog is
       // still open, so the real answer has to be awaited by polling.
       _awaitPermissionDecision =
           awaitPermissionDecision ??
           defaultTargetPlatform == TargetPlatform.macOS;

  final Future<LocationPermission> Function() _permissionRequester;
  final Future<LocationPermission> Function() _permissionChecker;
  final Future<Position> Function() _positionProvider;
  final Future<bool> Function() _serviceEnabledChecker;
  final bool _awaitPermissionDecision;
  final Duration decisionPollInterval;
  final Duration decisionTimeout;
  final Duration retryDelay;
  final int permissionRetryAttempts;

  bool isPermissionGranted(LocationPermission permission) =>
      permission == LocationPermission.whileInUse ||
      permission == LocationPermission.always;

  /// Returns the current permission status without prompting the user.
  Future<LocationPermission> checkPermission() async {
    try {
      return await _permissionChecker();
    } on Exception catch (e) {
      debugPrint('GPS -> Permission check error: $e');
      return LocationPermission.unableToDetermine;
    }
  }

  Future<bool> requestPermission() async {
    try {
      return isPermissionGranted(await _requestAndAwaitDecision());
    } on Exception catch (e) {
      debugPrint('GPS -> Permission request error: $e');
      return false;
    }
  }

  /// Requests the permission and, where needed, waits for the user's answer.
  Future<LocationPermission> _requestAndAwaitDecision() async {
    var permission = await _permissionRequester();
    if (!_awaitPermissionDecision) return permission;

    final deadline = DateTime.now().add(decisionTimeout);
    // `denied` means "not decided yet" here: a refusal is `deniedForever`.
    while (permission == LocationPermission.denied &&
        DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(decisionPollInterval);
      permission = await _permissionChecker();
    }
    return permission;
  }

  Future<Position?> getCurrentPosition() async {
    try {
      if (!await _serviceEnabledChecker()) {
        debugPrint('GPS -> Location services are disabled.');
        return null;
      }
      var permission = await _permissionChecker();
      if (permission == LocationPermission.denied) {
        permission = await _requestAndAwaitDecision();
      }
      if (!isPermissionGranted(permission)) {
        debugPrint('GPS -> Permission denied ($permission).');
        return null;
      }

      final position = await _readPositionWithRetry();
      debugPrint(
        'GPS -> lat: ${position.latitude}, lon: ${position.longitude} '
        '(accuracy: ${position.accuracy.toStringAsFixed(1)} m)',
      );
      return position;
    } on Exception catch (e) {
      debugPrint('GPS -> Positioning error: $e');
      return null;
    }
  }

  /// Right after the permission is granted the system can take a few seconds
  /// to actually unlock the location (notably on macOS), and the first fix can
  /// fail. A permission error is retried for a while, other errors only once.
  Future<Position> _readPositionWithRetry() async {
    var attempt = 0;
    while (true) {
      try {
        return await _positionProvider();
      } on PermissionDeniedException catch (e) {
        if (++attempt > permissionRetryAttempts) rethrow;
        debugPrint('GPS -> Permission not active yet ($attempt), retrying: $e');
        await Future<void>.delayed(retryDelay);
        // Do what a manual retry does: check the permission again before
        // reading the position (this refreshes the status on macOS).
        final status = await _permissionChecker();
        debugPrint('GPS -> Permission status: $status');
        if (status == LocationPermission.denied) {
          await _requestAndAwaitDecision();
        }
      } on Exception catch (e) {
        if (++attempt > 1) rethrow;
        debugPrint('GPS -> First attempt failed, retrying: $e');
        await Future<void>.delayed(retryDelay);
      }
    }
  }

  /// Provides continuous location updates during navigation.
  Stream<Position> watchPosition() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    );
  }

  static Future<Position> _defaultPositionProvider() =>
      Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
}
