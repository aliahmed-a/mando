import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// How long to wait for a fix before giving up.
///
/// `getCurrentPosition` has no timeout of its own, so without this the future
/// simply never completes when no fix arrives — indoors, with GPS disabled at
/// the OS level, or on an emulator with no location set. The screen sat on
/// "Getting location…" with the button disabled and no way forward.
const _fixTimeout = Duration(seconds: 15);

class LocationException implements Exception {
  const LocationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LocationFix {
  const LocationFix({required this.latitude, required this.longitude, required this.accuracyInMeters});

  final double latitude;
  final double longitude;
  final double accuracyInMeters;
}

class LocationService {
  const LocationService();

  Future<LocationFix> getCurrentFix() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException('Location services are turned off. Enable them to continue.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationException('Location permission was denied.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'Location permission is permanently denied. Enable it from app settings.',
      );
    }

    final Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: _fixTimeout,
        ),
      );
    } on TimeoutException {
      // Deliberately not falling back to getLastKnownPosition(): a stale fix
      // would let a visit be started from somewhere the rep isn't, which is
      // the one thing this check exists to prevent.
      throw const LocationException(
        "Couldn't get a location fix. Move somewhere with a clearer view of the sky and try again.",
      );
    }

    return LocationFix(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyInMeters: position.accuracy,
    );
  }
}
