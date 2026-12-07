import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class Location {
  static Position? _position;

  static Position? get position => _position;

  static Future<bool> get isPermissionGranted async {
    // Web pe seedha permission check
    if (kIsWeb) {
      try {
        final permission = await Geolocator.checkPermission();
        return permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse;
      } catch (e) {
        return false;
      }
    }
    final res = await Geolocator.checkPermission();
    switch (res) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return true;
      default:
        return false;
    }
  }

  static Future<bool> get getPermission async {
    try {
      if (kIsWeb) {
        // Web pe seedha getCurrentPosition call karo — browser khud permission maangega
        final res = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 10),
          ),
        );
        _position = res;
        return true;
      }

      if (!(await isPermissionGranted)) {
        final permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          await Geolocator.openLocationSettings();
          return false;
        }
      }
      return true;
    } catch (e) {
      debugPrint('ERROR getPermission: $e');
      return false;
    }
  }

  static Future<bool> get getLocation async {
    try {
      if (kIsWeb) {
        // Web pe timeout de do
        final res = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 15),
          ),
        );
        _position = res;
        return true;
      }

      final res = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      _position = res;
      return true;
    } catch (e) {
      debugPrint('ERROR getLocation: $e');
      return false;
    }
  }

  Future<Position> getPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    if (kIsWeb) {
      try {
        final res = await Geolocator.getCurrentPosition();
        _position = res;
        return res;
      } catch (e) {
        throw 'Could not get location on web: $e';
      }
    }

    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.openLocationSettings();
        throw 'Location permissions are denied';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      throw 'Location permissions are permanently denied.';
    }

    if (!serviceEnabled) {
      try {
        return await Geolocator.getCurrentPosition();
      } catch (e) {
        throw 'Please turn on your location.';
      }
    }

    final res = await Geolocator.getCurrentPosition();
    _position = res;
    return res;
  }
}
