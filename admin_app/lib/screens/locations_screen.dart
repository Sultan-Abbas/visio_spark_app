import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../data/campus_store.dart';
import '../models.dart';
import '../router.dart';
import '../theme.dart';
import '../theme_controller.dart';
import '../widgets/common.dart';

class LocationsScreen extends StatelessWidget {
  const LocationsScreen({super.key, required this.requestedSectionId});

  /// The section being shown, or null for all sections.
  /// Section from the URL; ignored if it no longer exists.
  final String? requestedSectionId;

  /// [requestedSectionId] if that section still exists.
  String? _sectionId(CampusStore store) =>
      store.section(requestedSectionId ?? '') == null
      ? null
      : requestedSectionId;

  void _openForm(BuildContext context, {Location? location}) {
    final store = context.read<CampusStore>();
    if (store.sections.isEmpty) {
      showMessage(context, 'Create a section first.');
      return;
    }
    context.push(
      location == null
          ? AppRoutes.newLocation(sectionId: _sectionId(store))
          : AppRoutes.editLocation(location.id),
    );
  }

  Future<void> _delete(BuildContext context, Location location) async {
    final store = context.read<CampusStore>();
    final confirmed = await confirmDelete(
      context,
      title: 'Delete "${location.name}"?',
      message: 'Its details and route link will be removed.',
    );
    if (!confirmed) return;
    final error = await store.run((repo) => repo.deleteLocation(location.id));
    if (context.mounted) showMessage(context, error ?? 'Location deleted');
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CampusStore>();
    final sectionId = _sectionId(store);
    final shown = sectionId == null
        ? store.locations
        : store.locationsIn(sectionId);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Locations'),
        actions: const [ThemeToggleButton(), AdminAvatar()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-location',
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add_location_alt),
        label: const Text('Location'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<String?>(
              key: ValueKey(sectionId),
              initialValue: sectionId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Section'),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All sections'),
                ),
                for (final s in store.sections)
                  DropdownMenuItem(value: s.id, child: Text(s.name)),
              ],
              onChanged: (id) => context.go(AppRoutes.locations(sectionId: id)),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? EmptyState(
                    icon: Icons.wrong_location_outlined,
                    message: sectionId == null
                        ? 'No locations yet. Add your first location.'
                        : 'This section has no locations yet.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
                    itemCount: shown.length,
                    itemBuilder: (context, i) {
                      final location = shown[i];
                      final section = store.section(location.sectionId);
                      return Card(
                        child: ListTile(
                          leading: SectionBadge(section: section),
                          title: Text(location.name),
                          subtitle: Text(
                            [
                              section?.name ?? '',
                              location.building,
                              location.floor,
                              location.roomNumber,
                            ].where((s) => s.isNotEmpty).join(' · '),
                          ),
                          onTap: () => _openForm(context, location: location),
                          trailing: IconButton(
                            tooltip: 'Delete location',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _delete(context, location),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
