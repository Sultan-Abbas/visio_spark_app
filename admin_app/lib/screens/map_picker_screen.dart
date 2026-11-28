import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../coordinates.dart';
import '../models.dart';
import '../services/gps.dart';
import '../theme.dart';
import '../widgets/campus_map.dart';
import '../widgets/common.dart';

/// Lets the admin choose a coordinate. Pops with the chosen [LatLng].
class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key, this.initial});

  final LatLng? initial;

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final _map = MapController();
  late LatLng? _picked = widget.initial;

  Future<void> _useGps() async {
    try {
      final position = await currentPosition();
      if (!mounted) return;
      setState(() => _picked = position);
      _map.move(position, 19);
    } on GpsException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pick on map')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            _picked == null
                ? 'Tap the map to place the pin.'
                : formatCoordinates(_picked!),
          ),
        ),
        Expanded(
          child: CampusMap(
            controller: _map,
            center: widget.initial ?? campusCenter,
            onTap: (point) => setState(() => _picked = point),
            layers: [
              if (_picked != null)
                MarkerLayer(
                  markers: [
                    pinMarker(_picked!, AppColors.destination, Icons.place),
                  ],
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _useGps,
                    icon: const Icon(Icons.my_location),
                    label: const Text('My location'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _picked == null
                        ? null
                        : () => context.pop(_picked),
                    icon: const Icon(Icons.check),
                    label: const Text('Use point'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
