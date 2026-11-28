import 'package:latlong2/latlong.dart';

import 'models.dart';

/// The waypoint routes start from: "Main Gate", else the first labelled one,
/// else the first waypoint. Null when there are no waypoints.
PathNode? startNode(PathNetwork network) {
  PathNode? labelled;
  for (final n in network.nodes) {
    if (n.label.toLowerCase() == 'main gate') return n;
    if (n.label.isNotEmpty) labelled ??= n;
  }
  return labelled ?? network.nodes.firstOrNull;
}

double metresBetween(LatLng a, LatLng b) => const Distance().distance(a, b);

double routeLength(List<LatLng> points) {
  var total = 0.0;
  for (var i = 1; i < points.length; i++) {
    total += metresBetween(points[i - 1], points[i]);
  }
  return total;
}

/// Dijkstra over the walkway network. Empty when the two aren't connected.
List<PathNode> shortestPath(PathNetwork network, String fromId, String toId) {
  final nodes = {for (final n in network.nodes) n.id: n};
  if (!nodes.containsKey(fromId) || !nodes.containsKey(toId)) return const [];

  final neighbours = <String, List<String>>{};
  for (final e in network.edges) {
    neighbours.putIfAbsent(e.fromNodeId, () => []).add(e.toNodeId);
    neighbours.putIfAbsent(e.toNodeId, () => []).add(e.fromNodeId);
  }

  final distance = <String, double>{fromId: 0};
  final previous = <String, String>{};
  final done = <String>{};
  while (true) {
    String? current;
    for (final entry in distance.entries) {
      if (done.contains(entry.key)) continue;
      if (current == null || entry.value < distance[current]!) {
        current = entry.key;
      }
    }
    if (current == null) return const [];
    if (current == toId) break;
    done.add(current);
    for (final next in neighbours[current] ?? const <String>[]) {
      if (!nodes.containsKey(next)) continue;
      final length =
          distance[current]! +
          metresBetween(nodes[current]!.position, nodes[next]!.position);
      if (length < (distance[next] ?? double.infinity)) {
        distance[next] = length;
        previous[next] = current;
      }
    }
  }

  final path = <PathNode>[];
  for (String? id = toId; id != null; id = previous[id]) {
    path.add(nodes[id]!);
  }
  return path.reversed.toList();
}

/// The line from the start waypoint to a location's pin, or empty when the
/// location has no route connected to the start.
List<LatLng> routeTo(PathNetwork network, Location location) {
  final start = startNode(network);
  final end = location.linkedNodeId;
  if (start == null || end == null) return const [];
  final path = shortestPath(network, start.id, end);
  if (path.isEmpty) return const [];
  return [for (final n in path) n.position, location.position];
}
