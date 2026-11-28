import 'package:latlong2/latlong.dart';

/// Reads "latitude, longitude" as copied from Google Maps. Null if invalid.
LatLng? parseCoordinates(String text) {
  final parts = text.replaceAll(RegExp(r'[()]'), '').split(',');
  if (parts.length != 2) return null;
  final lat = double.tryParse(parts[0].trim());
  final lng = double.tryParse(parts[1].trim());
  if (lat == null || lng == null) return null;
  if (!(lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180)) return null;
  return LatLng(lat, lng);
}

String formatCoordinates(LatLng p) =>
    '${p.latitude.toStringAsFixed(6)}, ${p.longitude.toStringAsFixed(6)}';
