import 'package:flutter/material.dart';

import '../data/campus_store.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'location_form_screen.dart';

class LocationsScreen extends StatelessWidget {
  const LocationsScreen({
    super.key,
    required this.store,
    required this.sectionId,
    required this.onSectionChanged,
  });

  final CampusStore store;

  /// The section being shown, or null for all sections.
  final String? sectionId;
  final ValueChanged<String?> onSectionChanged;

  void _openForm(BuildContext context, {Location? location}) {
    if (store.sections.isEmpty) {
      showMessage(context, 'Create a section first.');
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LocationFormScreen(
          store: store,
          location: location,
          sectionId: sectionId,
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Location location) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete "${location.name}"?',
      message: 'This cannot be undone.',
    );
    if (!confirmed) return;
    final error = await store.run((repo) => repo.deleteLocation(location.id));
    if (context.mounted) showMessage(context, error ?? 'Location deleted');
  }

  @override
  Widget build(BuildContext context) {
    final shown = sectionId == null
        ? store.locations
        : store.locationsIn(sectionId!);
    return Scaffold(
      appBar: AppBar(title: const Text('Locations')),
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
              onChanged: onSectionChanged,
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
                          leading: CircleAvatar(
                            backgroundColor: sectionColor(section),
                            foregroundColor: Colors.white,
                            child: Icon(sectionIcon(section)),
                          ),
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
