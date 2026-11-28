import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../data/campus_store.dart';
import '../router.dart';
import '../directions.dart';
import '../models.dart';
import '../routing.dart';
import '../services/gps.dart';
import '../theme.dart';
import '../widgets/campus_map.dart';
import '../widgets/common.dart';
import '../widgets/error_view.dart';

/// Dropdown value for starting from the phone's GPS position.
const _myLocation = 'my-location';

const _arrivalMetres = 15.0;

/// Beyond this from the campus centre, GPS guidance isn't useful.
const _offCampusMetres = 1500.0;

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key, required this.locationId});

  final String locationId;

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  final _map = MapController();
  StreamSubscription<Position>? _gps;
  late String _start = startNode(_store.network)?.id ?? _myLocation;
  LatLng? _position;

  /// For actions; build() watches the store so it redraws on changes.
  CampusStore get _store => context.read<CampusStore>();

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
  Widget build(BuildContext context) => Builder(
    builder: (context) {
      context.watch<CampusStore>();
      if (dataNotReady(_store) case final page?) return page;
      final location = _store.location(widget.locationId);
      if (location == null) {
        return ErrorScreen(
          kind: ErrorKind.gone,
          actionLabel: 'Back to home',
          onAction: () => context.go(AppRoutes.home),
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

    final allSteps = steps.isEmpty ? location.indoorSteps : steps;
    final headline = line.isEmpty || arrived || (fromGps && position == null)
        ? status
        : steps.first;
    final meta = [
      if (line.isNotEmpty) ...[
        '${(routeLength(line) / 75).ceil()} min',
        '${routeLength(line).round()} m',
      ],
      if (location.description.isNotEmpty) location.description,
    ].join(' · ');
    final label = [
      section?.name ?? '',
      location.building,
      location.floor,
    ].where((s) => s.isNotEmpty).join(' · ').toUpperCase();
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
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
          // Next instruction, floating over the map.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: _FloatingCard(
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back',
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    Icon(
                      arrived
                          ? Icons.flag_rounded
                          : line.isEmpty
                          ? Icons.info_outline
                          : Icons.turn_slight_right_rounded,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        headline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
          ),
          // Destination details and every step.
          DraggableScrollableSheet(
            initialChildSize: 0.34,
            minChildSize: 0.2,
            maxChildSize: 0.8,
            builder: (context, scroll) => Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(color: Color(0x22000000), blurRadius: 16),
                ],
              ),
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (label.isNotEmpty)
                    Text(
                      label,
                      style: text.labelSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    location.name,
                    style: text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (meta.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        meta,
                        style: text.bodyMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  if (line.isEmpty || arrived)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        status,
                        style: text.bodyMedium?.copyWith(
                          color: arrived ? AppColors.primary : AppColors.danger,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    'Start from',
                    style: text.labelLarge?.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _startChip(_myLocation, 'My location', Icons.my_location),
                      for (final n in starts)
                        _startChip(
                          n.id,
                          n.label.isEmpty ? 'Start point' : n.label,
                          Icons.flag_outlined,
                        ),
                    ],
                  ),
                  if (!startStillExists)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'That start point was removed. Choose another.',
                        style: text.bodySmall?.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  if (allSteps.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text(
                      'Directions',
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    for (final (i, step) in allSteps.indexed)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          radius: 13,
                          backgroundColor: AppColors.mintTint,
                          foregroundColor: AppColors.primary,
                          child: Text('${i + 1}'),
                        ),
                        title: Text(step),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _startChip(String value, String label, IconData icon) => ChoiceChip(
    avatar: Icon(icon, size: 16),
    label: Text(label),
    selected: _start == value,
    showCheckmark: false,
    selectedColor: AppColors.mintTint,
    side: const BorderSide(color: AppColors.border),
    onSelected: (_) {
      if (_start != value) _changeStart(value);
    },
  );
}

class _FloatingCard extends StatelessWidget {
  const _FloatingCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    elevation: 4,
    shadowColor: const Color(0x33000000),
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: child,
    ),
  );
}
