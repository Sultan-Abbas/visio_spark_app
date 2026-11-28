import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../data/campus_repository.dart';
import '../data/campus_store.dart';
import '../models.dart';
import '../routing.dart';
import '../router.dart';
import '../services/gps.dart';
import '../theme.dart';
import '../widgets/campus_map.dart';
import '../widgets/common.dart';
import '../widgets/error_view.dart';

/// A point of the route being drawn: an existing waypoint or a new one.
typedef _Point = ({String? nodeId, LatLng position});

/// GPS points this close to an existing waypoint reuse it.
const _snapMetres = 5.0;

/// A new route starting this close to a waypoint is joined to it.
const _autoJoinMetres = 30.0;

/// GPS fixes less accurate than this are skipped while recording.
const _maxErrorMetres = 25.0;

/// Draws the route to one location and edits the shared waypoint network.
class RouteEditorScreen extends StatefulWidget {
  const RouteEditorScreen({super.key, required this.locationId});

  final String locationId;

  @override
  State<RouteEditorScreen> createState() => _RouteEditorScreenState();
}

class _RouteEditorScreenState extends State<RouteEditorScreen> {
  final _map = MapController();
  final _draft = <_Point>[];
  StreamSubscription<Position>? _recording;
  bool _starting = false;
  bool _saving = false;
  String? _movingId;

  /// For actions; build() watches the store so it redraws on changes.
  CampusStore get _store => context.read<CampusStore>();

  @override
  void dispose() {
    _recording?.cancel();
    super.dispose();
  }

  void _addPoint(_Point point) {
    final last = _draft.lastOrNull;
    if (last != null &&
        (point.nodeId != null
            ? last.nodeId == point.nodeId
            : last.position == point.position)) {
      return;
    }
    setState(() => _draft.add(point));
  }

  Future<void> _onMapTap(LatLng at) async {
    if (_saving) return;
    final moving = _store.network.node(_movingId);
    if (moving == null) {
      _addPoint((nodeId: null, position: at));
      return;
    }
    setState(() => _movingId = null);
    final error = await _store.run(
      (repo) => repo.updateNode(
        PathNode(id: moving.id, position: at, label: moving.label),
      ),
    );
    if (mounted) showMessage(context, error ?? 'Waypoint moved');
  }

  Future<void> _toggleRecording() async {
    if (_recording != null) {
      await _recording!.cancel();
      if (mounted) setState(() => _recording = null);
      return;
    }
    setState(() => _starting = true);
    try {
      await ensureGpsPermission();
      if (!mounted) return;
      _recording = positionStream().listen(
        _onGps,
        onError: (Object _) {
          _recording?.cancel();
          if (!mounted) return;
          setState(() => _recording = null);
          showMessage(context, 'GPS stopped. Check location and retry.');
        },
      );
      showMessage(context, 'Recording. Walk the route with the screen on.');
    } on GpsException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  void _onGps(Position fix) {
    if (!mounted || fix.accuracy > _maxErrorMetres) return;
    _addGpsPoint(LatLng(fix.latitude, fix.longitude));
  }

  /// Adds the phone's current position once, as the design's "Add waypoint".
  Future<void> _addCurrentPosition() async {
    try {
      final at = await currentPosition();
      if (mounted) _addGpsPoint(at);
    } on GpsException catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  /// Adds a GPS point, reusing a waypoint within a few metres of it.
  void _addGpsPoint(LatLng at) {
    PathNode? near;
    var best = _snapMetres;
    for (final node in _store.network.nodes) {
      final d = metresBetween(node.position, at);
      if (d <= best) {
        best = d;
        near = node;
      }
    }
    _addPoint(
      near == null
          ? (nodeId: null, position: at)
          : (nodeId: near.id, position: near.position),
    );
    _map.move(at, _map.camera.zoom);
  }

  /// Adds the drawn points to the network and ends the route at this location.
  Future<void> _save(Location location) async {
    await _recording?.cancel();
    if (!mounted) return;
    setState(() {
      _recording = null;
      _saving = true;
    });
    final points = List.of(_draft);
    final firstEver = _store.network.nodes.isEmpty;
    // A route that starts on empty map is joined to a waypoint close by, so
    // it connects to the rest of the campus network.
    final join = points.first.nodeId == null
        ? nearestNode(_store.network, points.first.position, _autoJoinMetres)
        : null;
    final error = await _store.run((CampusRepository repo) async {
      String? previous = join?.id;
      for (var i = 0; i < points.length; i++) {
        final id =
            points[i].nodeId ??
            await repo.addNode(
              PathNode(
                id: '',
                position: points[i].position,
                label: firstEver && i == 0 ? 'Main Gate' : '',
              ),
            );
        if (previous != null) await repo.addEdge(previous, id);
        previous = id;
      }
      await repo.updateLocation(location.withLinkedNode(previous));
    });
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (error == null) _draft.clear();
    });
    final saved = _store.location(location.id);
    final connected =
        saved != null && routeTo(_store.network, saved).isNotEmpty;
    showMessage(
      context,
      error ??
          (connected
              ? 'Route saved and linked to ${location.name}'
              : 'Saved, but not connected to the start. Begin the route on '
                    'an existing waypoint.'),
    );
  }

  /// Adds the shortest walkway joining this route to the Main Gate network.
  Future<void> _connect(
    ({String from, String to, double metres}) bridge,
  ) async {
    setState(() => _saving = true);
    final error = await _store.run(
      (repo) => repo.addEdge(bridge.from, bridge.to),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    showMessage(
      context,
      error ?? 'Connected. The route now reaches the start.',
    );
  }

  Future<void> _unlink(Location location) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete this route?',
      message: '"${location.name}" will have no route. Shared waypoints stay.',
    );
    if (!confirmed) return;
    final error = await _store.run(
      (repo) => repo.updateLocation(location.withLinkedNode(null)),
    );
    if (mounted) showMessage(context, error ?? 'Route deleted');
  }

  Future<void> _editNode(PathNode node) async {
    if (_draft.isNotEmpty || _recording != null) {
      showMessage(context, 'Save or clear the new route first.');
      return;
    }
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (value, icon, label) in const [
              ('rename', Icons.label_outline, 'Name waypoint'),
              ('move', Icons.open_with, 'Move waypoint'),
              ('delete', Icons.delete_outline, 'Delete waypoint'),
            ])
              ListTile(
                leading: Icon(icon),
                title: Text(label),
                onTap: () => Navigator.pop(context, value),
              ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'move':
        setState(() => _movingId = node.id);
      case 'rename':
        final label = await showDialog<String>(
          context: context,
          builder: (_) => _LabelDialog(initial: node.label),
        );
        if (label == null) return;
        final error = await _store.run(
          (repo) => repo.updateNode(
            PathNode(id: node.id, position: node.position, label: label),
          ),
        );
        if (mounted) showMessage(context, error ?? 'Waypoint named');
      case 'delete':
        final confirmed = await confirmDelete(
          context,
          title: 'Delete waypoint?',
          message:
              'Its walkways are removed, and routes ending here are '
              'unlinked.',
        );
        if (!confirmed) return;
        final error = await _store.run((repo) => repo.deleteNode(node.id));
        if (mounted) showMessage(context, error ?? 'Waypoint deleted');
    }
  }

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard unsaved route?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) context.pop();
  }

  Marker _nodeMarker(PathNode node, String? startId) {
    final isStart = node.id == startId;
    return Marker(
      point: node.position,
      width: 32,
      height: 32,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _movingId != null || _saving
            ? null
            : () => _addPoint((nodeId: node.id, position: node.position)),
        onLongPress: () => _editNode(node),
        child: Tooltip(
          message: node.label.isEmpty ? 'Waypoint' : node.label,
          triggerMode: TooltipTriggerMode.manual,
          child: Center(
            child: Container(
              width: isStart ? 22 : 16,
              height: isStart ? 22 : 16,
              decoration: BoxDecoration(
                color: node.id == _movingId
                    ? AppColors.destination
                    : isStart
                    ? Colors.white
                    : AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isStart ? AppColors.primary : Colors.white,
                  width: isStart ? 4 : 2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _draft.isEmpty,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _confirmLeave();
    },
    child: Builder(
      builder: (context) {
        context.watch<CampusStore>();
        if (dataNotReady(_store) case final page?) return page;
        final location = _store.location(widget.locationId);
        if (location == null) {
          return ErrorScreen(
            kind: ErrorKind.gone,
            message: 'This location was deleted, so its route can no longer be edited.',
            actionLabel: 'Back to routes',
            onAction: () => context.go(AppRoutes.routes),
          );
        }
        return _editor(location);
      },
    ),
  );

  Widget _editor(Location location) {
    final network = _store.network;
    final startId = startNode(network)?.id;
    final saved = routeTo(network, location);
    final section = _store.section(location.sectionId);

    final bridge = _draft.isEmpty && location.linkedNodeId != null
        ? bridgeToStart(network, location.linkedNodeId!)
        : null;
    final status = _movingId != null
        ? 'Tap the new position for the waypoint.'
        : _draft.isNotEmpty
        ? '${_draft.length} points · '
              '${routeLength([for (final p in _draft) p.position]).round()} m'
        : saved.isNotEmpty
        ? 'Current route: ${routeLength(saved).round()} m from the start'
        : network.nodes.isEmpty
        ? 'Tap the map at the Main Gate, then along the path.'
        : bridge != null
        ? 'Not connected to ${startNode(network)?.label.isNotEmpty == true ? startNode(network)!.label : 'the start'}: '
              '${bridge.metres.round()} m gap'
        : location.linkedNodeId != null
        ? 'Route is not connected to the start.'
        : 'No route yet.';

    final drawn = [for (final p in _draft) p.position];
    final headline = _draft.isNotEmpty
        ? '${_draft.length} waypoint${_draft.length == 1 ? '' : 's'} · '
              '${routeLength(drawn).round()} m'
        : status;
    final text = Theme.of(context).textTheme;
    final busy = _saving || _movingId != null;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: CampusMap(
              controller: _map,
              center: location.position,
              onTap: _onMapTap,
              layers: [
                PolylineLayer(
                  polylines: [
                    for (final edge in network.edges)
                      if (network.node(edge.fromNodeId) != null &&
                          network.node(edge.toNodeId) != null)
                        Polyline(
                          points: [
                            network.node(edge.fromNodeId)!.position,
                            network.node(edge.toNodeId)!.position,
                          ],
                          strokeWidth: 4,
                          color: AppColors.network,
                        ),
                    if (saved.isNotEmpty && _draft.isEmpty)
                      Polyline(
                        points: saved,
                        strokeWidth: 6,
                        color: AppColors.primary,
                      ),
                    if (_draft.length > 1)
                      Polyline(
                        points: drawn,
                        strokeWidth: 5,
                        color: AppColors.primary,
                        pattern: const StrokePattern.dotted(),
                      ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    pinMarker(
                      location.position,
                      AppColors.destination,
                      sectionIcon(section),
                    ),
                    for (final node in network.nodes)
                      _nodeMarker(node, startId),
                    for (final p in _draft)
                      if (p.nodeId == null)
                        Marker(
                          point: p.position,
                          width: 12,
                          height: 12,
                          child: const IgnorePointer(
                            child: CircleAvatar(
                              backgroundColor: AppColors.primary,
                            ),
                          ),
                        ),
                  ],
                ),
              ],
            ),
          ),
          // Title card, as in the design: route name, progress, REC badge.
          // Pinned to the top so the rest of the map still takes taps.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: _FloatingPanel(
                  padding: const EdgeInsets.fromLTRB(4, 6, 12, 6),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Back',
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.maybePop(context),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Route to ${location.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              headline,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_recording != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'REC',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        )
                      else if (location.linkedNodeId != null && _draft.isEmpty)
                        IconButton(
                          tooltip: 'Delete route',
                          icon: const Icon(Icons.link_off),
                          onPressed: () => _unlink(location),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Controls, as in the design: record, add waypoint, save.
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: _FloatingPanel(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Tap the map or a dot to add points; end near the '
                        'orange pin. Hold a dot to edit it.',
                        textAlign: TextAlign.center,
                        style: text.bodySmall?.copyWith(color: AppColors.muted),
                      ),
                      const SizedBox(height: 10),
                      if (bridge != null) ...[
                        FilledButton.icon(
                          onPressed: busy ? null : () => _connect(bridge),
                          icon: const Icon(Icons.link_rounded),
                          label: Text(
                            'Connect to ${startNode(network)?.label.isNotEmpty == true ? startNode(network)!.label : 'start'} '
                            '(${bridge.metres.round()} m)',
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      _recording == null
                          ? OutlinedButton.icon(
                              onPressed: _starting || busy
                                  ? null
                                  : _toggleRecording,
                              icon: const Icon(Icons.fiber_manual_record),
                              label: const Text('Record GPS'),
                            )
                          : FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.danger,
                              ),
                              onPressed: _toggleRecording,
                              icon: const Icon(Icons.stop),
                              label: const Text('Stop GPS recording'),
                            ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          IconButton.outlined(
                            tooltip: 'Undo last point',
                            icon: const Icon(Icons.undo),
                            onPressed: _draft.isEmpty || _saving
                                ? null
                                : () => setState(_draft.removeLast),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.highlight,
                                foregroundColor: AppColors.ink,
                              ),
                              onPressed: busy ? null : _addCurrentPosition,
                              child: const Text(
                                'Add waypoint',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              onPressed: _draft.isEmpty || _saving
                                  ? null
                                  : () => _save(location),
                              child: Text(
                                _saving ? 'Saving…' : 'Save route',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A white rounded card floating over the map.
class _FloatingPanel extends StatelessWidget {
  const _FloatingPanel({required this.child, required this.padding});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    elevation: 4,
    shadowColor: const Color(0x33000000),
    borderRadius: BorderRadius.circular(18),
    child: Padding(padding: padding, child: child),
  );
}

class _LabelDialog extends StatefulWidget {
  const _LabelDialog({required this.initial});

  final String initial;

  @override
  State<_LabelDialog> createState() => _LabelDialogState();
}

class _LabelDialogState extends State<_LabelDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Waypoint name'),
    content: TextField(
      controller: _text,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      decoration: const InputDecoration(hintText: 'e.g. Main Gate'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _text.text.trim()),
        child: const Text('Save'),
      ),
    ],
  );
}
