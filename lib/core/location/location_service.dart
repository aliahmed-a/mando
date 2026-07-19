import 'package:geolocator/geolocator.dart';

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

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    return LocationFix(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyInMeters: position.accuracy,
    );
  }
}
