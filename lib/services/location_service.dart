import 'package:geolocator/geolocator.dart';

class LocationService {
  bool isPermissionGranted(LocationPermission permission) {
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }
}