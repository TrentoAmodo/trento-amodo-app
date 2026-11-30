import 'package:geolocator/geolocator.dart';

class LocationService {
  LocationService({
    Future<LocationPermission> Function()? permissionRequester,
  }) : _permissionRequester =
           permissionRequester ?? Geolocator.requestPermission;

  final Future<LocationPermission> Function() _permissionRequester;

  bool isPermissionGranted(LocationPermission permission) {
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  Future<bool> requestPermission() async {
    return false;
  }
}