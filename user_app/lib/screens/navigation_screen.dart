import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../data/campus_store.dart';
import '../directions.dart';
import '../models.dart';
import '../routing.dart';
import '../services/gps.dart';
import '../theme.dart';
import '../widgets/campus_map.dart';
import '../widgets/common.dart';

/// Dropdown value for starting from the phone's GPS position.
const _myLocation = 'my-location';

const _arrivalMetres = 15.0;

/// Beyond this from the campus centre, GPS guidance isn't useful.
const _offCampusMetres = 1500.0;

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({
    super.key,
    required this.store,
    required this.locationId,
  });

  final CampusStore store;
  final String locationId;

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  final _map = MapController();
  StreamSubscription<Position>? _gps;
  late String _start = startNode(widget.store.network)?.id ?? _myLocation;
  LatLng? _position;

  CampusStore get _store => widget.store;

  @override
  void initState() {
    super.initState();
    if (_start == _myLocation) _useMyLocation();
  }

  @override
  void dispose() {
    _gps?.cancel();
    super.dispose();
  }

  /// A fixed start to fall back on when GPS can't be used.
  void _fallBack(String reason) {
    _gps?.cancel();
    _gps = null;
    if (!mounted) return;
    final fixed = startNode(_store.network)?.id;
    setState(() {
      _position = null;
      if (fixed != null) _start = fixed;
    });
    showMessage(context, reason);
  }

  Future<void> _useMyLocation() async {
    try {
      final first = await currentPosition();
      // The user may have switched start while GPS was working.
      if (!mounted || _start != _myLocation) return;
      _onPosition(first);
      _map.move(first, 18);
      await _gps?.cancel();
      _gps = positionStream().listen(
        (p) => _onPosition(LatLng(p.latitude, p.longitude)),
        onError: (Object _) =>
            _fallBack('GPS stopped. Showing the route from the start point.'),
      );
    } on GpsException catch (e) {
      if (mounted && _start == _myLocation) _fallBack(e.message);
    }
  }

  void _onPosition(LatLng position) {
    if (!mounted || _start != _myLocation) return;
    setState(() => _position = position);
  }

  void _changeStart(String start) {
    setState(() {
      _start = start;
      _position = null;
    });
    _gps?.cancel();
    _gps = null;
    if (start == _myLocation) {
      _useMyLocation();
    } else {
      final node = _store.network.node(start);
      if (node != null) _map.move(node.position, 18);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _store,
    builder: (context, _) {
      final location = _store.location(widget.locationId);
      if (location == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Navigation')),
          body: const EmptyState(
            icon: Icons.wrong_location_outlined,
            message: 'This location is no longer available.',
          ),
        );
      }
      return _navigation(location);
    },
  );

  Widget _navigation(Location location) {
    final network = _store.network;
    final section = _store.section(location.sectionId);
    final position = _position;
    final fromGps = _start == _myLocation;
    final fromNode = fromGps
        ? (position == null ? null : nearestNode(network, position)?.id)
        : _start;
    final line = fromNode == null
        ? const <LatLng>[]
        : navigationLine(
            network,
            location,
            fromNodeId: fromNode,
            position: position,
          );
    final steps = directionSteps(network, line, location);

    final arrived =
        position != null &&
        metresBetween(position, location.position) <= _arrivalMetres;
    final offCampus =
        position != null &&
        metresBetween(position, campusCenter) > _offCampusMetres;

    final String status;
    if (fromGps && position == null) {
      status = 'Finding your location…';
    } else if (arrived) {
      status = "You've arrived. Follow the indoor steps below.";
    } else if (line.isEmpty) {
      status = 'No path to this location yet.';
    } else if (offCampus) {
      status = "You're away from campus. Choose a campus start point.";
    } else {
      status =
          '${routeLength(line).round()} m · about '
          '${(routeLength(line) / 75).ceil()} min walk';
    }

    final starts = [
      for (final n in network.nodes)
        if (n.label.isNotEmpty || n.id == _start) n,
    ];
    final startStillExists = fromGps || starts.any((n) => n.id == _start);
    final startPoint = network.node(_start)?.position;

    return Scaffold(
      appBar: AppBar(title: Text('To ${location.name}')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: DropdownButtonFormField<String>(
              key: ValueKey(_start),
              initialValue: startStillExists ? _start : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Start from'),
              items: [
                const DropdownMenuItem(
                  value: _myLocation,
                  child: Text('My location'),
                ),
                for (final n in starts)
                  DropdownMenuItem(
                    value: n.id,
                    child: Text(n.label.isEmpty ? 'Start point' : n.label),
                  ),
              ],
              onChanged: (v) => _changeStart(v!),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              status,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Expanded(
            flex: 3,
            child: CampusMap(
              controller: _map,
              center: startPoint ?? location.position,
              layers: [
                PolylineLayer(
                  polylines: [
                    if (line.isNotEmpty)
                      Polyline(
                        points: line,
                        strokeWidth: 6,
                        color: AppColors.primary,
                      ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    if (!fromGps && startPoint != null)
                      Marker(
                        point: startPoint,
                        width: 20,
                        height: 20,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary,
                              width: 4,
                            ),
                          ),
                        ),
                      ),
                    pinMarker(
                      location.position,
                      AppColors.destination,
                      sectionIcon(section),
                    ),
                    if (position != null)
                      Marker(
                        point: position,
                        width: 22,
                        height: 22,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A73E8),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 4),
                children: [
                  // Without a route, the indoor steps still help.
                  for (final (i, step)
                      in (steps.isEmpty ? location.indoorSteps : steps).indexed)
                    ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 13,
                        backgroundColor: AppColors.mintTint,
                        foregroundColor: AppColors.primary,
                        child: Text('${i + 1}'),
                      ),
                      title: Text(step),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
