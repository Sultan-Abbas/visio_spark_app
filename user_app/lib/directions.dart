import 'package:latlong2/latlong.dart';

import 'models.dart';
import 'routing.dart';

/// Direction changes sharper than this are announced as turns.
const _turnDegrees = 35.0;

/// Segments shorter than this are too small to give a reliable heading.
const _minSegmentMetres = 3.0;

/// The waypoint nearest to [point], or null when there are none.
PathNode? nearestNode(PathNetwork network, LatLng point) {
  PathNode? nearest;
  var best = double.infinity;
  for (final node in network.nodes) {
    final d = metresBetween(node.position, point);
    if (d < best) {
      best = d;
      nearest = node;
    }
  }
  return nearest;
}

/// The line to walk from [fromNodeId] to the location's pin. When [position]
/// is given, the line begins there. Empty when no path connects them.
List<LatLng> navigationLine(
  PathNetwork network,
  Location destination, {
  required String fromNodeId,
  LatLng? position,
}) {
  final end = destination.linkedNodeId;
  if (end == null) return const [];
  final nodes = shortestPath(network, fromNodeId, end);
  if (nodes.isEmpty) return const [];
  // Don't send the user back to a waypoint they have already passed.
  final skipFirst =
      position != null &&
      nodes.length > 1 &&
      metresBetween(position, nodes[1].position) <
          metresBetween(nodes[0].position, nodes[1].position);
  return [
    ?position,
    for (final n in nodes.skip(skipFirst ? 1 : 0)) n.position,
    destination.position,
  ];
}

/// Written steps for walking [line] to [destination].
List<String> directionSteps(
  PathNetwork network,
  List<LatLng> line,
  Location destination,
) {
  if (line.length < 2) return const [];

  String? labelAt(LatLng point) {
    for (final n in network.nodes) {
      if (n.position == point && n.label.isNotEmpty) return n.label;
    }
    return null;
  }

  final steps = <String>[];
  var instruction = 'Walk';
  var walked = 0.0;
  double? heading;

  void finishStretch() {
    if (walked >= 1) steps.add('$instruction ${walked.round()} m');
  }

  for (var i = 1; i < line.length; i++) {
    final from = line[i - 1];
    final length = metresBetween(from, line[i]);
    if (length >= _minSegmentMetres) {
      final next = const Distance().bearing(from, line[i]);
      if (heading != null) {
        // Positive is clockwise, which is a right turn.
        final change = (next - heading + 540) % 360 - 180;
        if (change.abs() > _turnDegrees) {
          finishStretch();
          final side = change > 0 ? 'right' : 'left';
          final label = labelAt(from);
          instruction =
              'Turn $side${label == null ? '' : ' at $label'}, '
              'then walk';
          walked = 0;
        }
      }
      heading = next;
    }
    walked += length;
  }
  finishStretch();

  return [
    ...steps,
    'Arrive at ${destination.building.isEmpty ? destination.name : destination.building}',
    ...destination.indoorSteps,
  ];
}
