import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  LocationService({
    Future<LocationPermission> Function()? permissionRequester,
    Future<Position> Function()? positionProvider,
  }) : _permissionRequester =
           permissionRequester ?? Geolocator.requestPermission,
       _positionProvider = positionProvider ?? _defaultPositionProvider;

  final Future<LocationPermission> Function() _permissionRequester;
  final Future<Position> Function() _positionProvider;

  bool isPermissionGranted(LocationPermission permission) =>
      permission == LocationPermission.whileInUse ||
      permission == LocationPermission.always;

  Future<bool> requestPermission() async {
    try {
      final permission = await _permissionRequester();
      return isPermissionGranted(permission);
    } on Exception catch (e) {
      debugPrint('GPS -> Errore richiesta permesso: $e');
      return false;
    }
  }

  Future<Position?> getCurrentPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        debugPrint('GPS -> Servizi di localizzazione disattivati.');
        return null;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await _permissionRequester();
      }
      if (!isPermissionGranted(permission)) {
        debugPrint('GPS -> Permesso negato ($permission).');
        return null;
      }

      final position = await _positionProvider();
      debugPrint(
        'GPS -> lat: ${position.latitude}, lon: ${position.longitude} '
        '(precisione: ${position.accuracy.toStringAsFixed(1)} m)',
      );
      return position;
    } on Exception catch (e) {
      debugPrint('GPS -> Errore rilevamento: $e');
      return null;
    }
  }

  static Future<Position> _defaultPositionProvider() =>
      Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
}
