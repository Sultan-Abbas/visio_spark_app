import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models.dart';

/// OpenStreetMap view of the campus.
class CampusMap extends StatelessWidget {
  const CampusMap({
    super.key,
    this.center = campusCenter,
    this.controller,
    this.onTap,
    this.layers = const [],
  });

  /// Tests turn this off so no network requests are made.
  static bool loadTiles = true;

  final LatLng center;
  final MapController? controller;
  final ValueChanged<LatLng>? onTap;
  final List<Widget> layers;

  @override
  Widget build(BuildContext context) => FlutterMap(
    mapController: controller,
    options: MapOptions(
      initialCenter: center,
      initialZoom: 18,
      maxZoom: 21,
      interactionOptions: const InteractionOptions(
        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
      ),
      onTap: onTap == null ? null : (_, point) => onTap!(point),
    ),
    children: [
      if (loadTiles)
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.visiospark.campus_navigator_admin',
          maxNativeZoom: 19,
        ),
      ...layers,
      const SimpleAttributionWidget(source: Text('OpenStreetMap contributors')),
    ],
  );
}

/// A pin whose tip sits on the coordinate.
Marker pinMarker(
  LatLng point,
  Color color,
  IconData icon, {
  VoidCallback? onTap,
}) => Marker(
  point: point,
  width: 44,
  height: 44,
  alignment: Alignment.topCenter,
  child: GestureDetector(
    onTap: onTap,
    child: Stack(
      alignment: Alignment.topCenter,
      children: [
        Icon(Icons.location_pin, size: 44, color: color),
        Positioned(
          top: 8,
          child: CircleAvatar(
            radius: 9,
            backgroundColor: color,
            child: Icon(icon, size: 13, color: Colors.white),
          ),
        ),
      ],
    ),
  ),
);
