import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';

import '../data/campus_store.dart';
import '../recent_places.dart';
import '../saved_places.dart';
import '../widgets/common.dart';
import '../router.dart';
import '../theme.dart';
import '../widgets/campus_map.dart';
import '../widgets/error_view.dart';

class LocationDetailsScreen extends StatelessWidget {
  const LocationDetailsScreen({super.key, required this.locationId});

  final String locationId;

  @override
  Widget build(BuildContext context) => Builder(
    builder: (context) {
      final store = context.watch<CampusStore>();
      if (dataNotReady(store) case final page?) return page;
      final location = store.location(locationId);
      if (location == null) {
        return ErrorScreen(
          kind: ErrorKind.gone,
          actionLabel: 'Back to home',
          onAction: () => context.go(AppRoutes.home),
        );
      }
      // Remember it for the Recent list on Home.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<RecentPlaces>().add(location.id),
      );
      final section = store.section(location.sectionId);
      final text = Theme.of(context).textTheme;
      final label = [
        section?.name ?? '',
        location.building,
        location.floor,
      ].where((v) => v.isNotEmpty).join(' · ').toUpperCase();
      final facts = [
        (Icons.apartment_rounded, 'Building', location.building),
        (Icons.layers_rounded, 'Floor', location.floor),
        (Icons.meeting_room_rounded, 'Room', location.roomNumber),
        (Icons.person_rounded, 'Teacher', location.teacherName),
      ].where((f) => f.$3.isNotEmpty).toList();
      return Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 240,
              actions: [_SaveButton(locationId: location.id)],
              backgroundColor: AppColors.background,
              flexibleSpace: FlexibleSpaceBar(
                background: CampusMap(
                  key: ValueKey(location.position),
                  center: location.position,
                  layers: [
                    MarkerLayer(
                      markers: [
                        pinMarker(
                          location.position,
                          AppColors.destination,
                          sectionIcon(section),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                    if (location.description.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          location.description,
                          style: text.bodyMedium?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    if (facts.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final (icon, name, value) in facts)
                            _Fact(icon: icon, label: name, value: value),
                        ],
                      ),
                    ],
                    if (location.indoorSteps.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      Text(
                        'Inside the building',
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (final (i, step) in location.indoorSteps.indexed)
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
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton.icon(
              onPressed: () => context.push(AppRoutes.navigate(location.id)),
              icon: const Icon(Icons.navigation),
              label: const Text('Start navigation'),
            ),
          ),
        ),
      );
    },
  );
}

/// One fact about the place, such as its floor, in a tinted tile.
class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.mintTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: text.labelSmall?.copyWith(color: AppColors.muted),
              ),
              Text(
                value,
                style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bookmark toggle for the Saved tab.
class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.locationId});

  final String locationId;

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<SavedPlaces>().contains(locationId);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: IconButton.filledTonal(
        tooltip: saved ? 'Remove from saved' : 'Save place',
        icon: Icon(
          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        ),
        onPressed: () {
          final nowSaved = context.read<SavedPlaces>().toggle(locationId);
          showMessage(
            context,
            nowSaved
                ? 'Saved. Find it in the Saved tab.'
                : 'Removed from saved',
          );
        },
      ),
    );
  }
}
