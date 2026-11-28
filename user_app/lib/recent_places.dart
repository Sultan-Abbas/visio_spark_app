import 'package:flutter/foundation.dart';

/// Locations opened in this session, newest first. Not saved between runs.
class RecentPlaces extends ValueNotifier<List<String>> {
  RecentPlaces() : super(const []);

  static const _limit = 3;

  void add(String locationId) {
    if (value.firstOrNull == locationId) return;
    value = [
      locationId,
      ...value.where((id) => id != locationId),
    ].take(_limit).toList();
  }
}

final recentPlaces = RecentPlaces();
