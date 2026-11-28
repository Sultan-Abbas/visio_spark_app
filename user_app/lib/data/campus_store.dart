import 'package:flutter/foundation.dart';

import '../models.dart';
import 'campus_repository.dart';

/// Holds the loaded data and tells screens when it changes.
class CampusStore extends ChangeNotifier {
  CampusStore(this.repository);

  final CampusRepository repository;

  List<Section> sections = const [];
  List<Location> locations = const [];
  PathNetwork network = const PathNetwork();
  bool loading = true;
  String? loadError;

  Future<void> load() async {
    try {
      sections = await repository.getSections();
      locations = await repository.getLocations();
      network = await repository.getPathNetwork();
      loadError = null;
    } catch (e) {
      loadError = 'Could not load campus data.';
      debugPrint('Load failed: $e');
    }
    loading = false;
    notifyListeners();
  }

  /// Runs a change, then reloads. Returns an error message, or null on success.
  Future<String?> run(
    Future<void> Function(CampusRepository repo) change,
  ) async {
    String? error;
    try {
      await change(repository);
    } catch (e) {
      error = 'Could not save the change. Please try again.';
      debugPrint('Save failed: $e');
    }
    await load();
    return error;
  }

  Section? section(String id) {
    for (final s in sections) {
      if (s.id == id) return s;
    }
    return null;
  }

  Location? location(String id) {
    for (final l in locations) {
      if (l.id == id) return l;
    }
    return null;
  }

  List<Location> locationsIn(String sectionId) =>
      locations.where((l) => l.sectionId == sectionId).toList();
}
