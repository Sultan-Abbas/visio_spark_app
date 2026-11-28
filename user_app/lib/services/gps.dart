import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// A reason GPS can't be used, worded for the person using the app.
class GpsException implements Exception {
  const GpsException(this.message);

  final String message;
}

Future<void> ensureGpsPermission() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const GpsException('Location is turned off. Turn it on and retry.');
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw const GpsException(
      'Location permission denied. Allow it in app settings.',
    );
  }
}

Future<LatLng> currentPosition() async {
  await ensureGpsPermission();
  try {
    final p = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return LatLng(p.latitude, p.longitude);
  } catch (_) {
    throw const GpsException('Could not get a GPS fix. Try again outdoors.');
  }
}

/// Positions as the user walks, roughly one every few metres.
Stream<Position> positionStream() => Geolocator.getPositionStream(
  locationSettings: const LocationSettings(
    accuracy: LocationAccuracy.best,
    distanceFilter: 5,
  ),
);
