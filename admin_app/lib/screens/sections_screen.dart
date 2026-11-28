import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../data/campus_store.dart';
import '../models.dart';
import '../router.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'section_dialog.dart';

class SectionsScreen extends StatelessWidget {
  const SectionsScreen({super.key});

  Future<void> _create(BuildContext context) async {
    final store = context.read<CampusStore>();
    final name = await showSectionDialog(context, existing: store.sections);
    if (name == null) return;
    final order = store.sections.isEmpty
        ? 1
        : store.sections.last.sortOrder + 1;
    final style = sectionStyle(name, order);
    final error = await store.run(
      (repo) => repo.addSection(
        Section(
          id: '',
          name: name,
          color: style.color,
          icon: style.icon,
          sortOrder: order,
        ),
      ),
    );
    if (context.mounted) showMessage(context, error ?? '"$name" created');
  }

  Future<void> _rename(BuildContext context, Section section) async {
    final store = context.read<CampusStore>();
    final name = await showSectionDialog(
      context,
      existing: store.sections,
      editing: section,
    );
    if (name == null || name == section.name) return;
    final error = await store.run(
      (repo) => repo.renameSection(section.id, name),
    );
    if (context.mounted) showMessage(context, error ?? 'Section renamed');
  }

  Future<void> _delete(BuildContext context, Section section) async {
    final store = context.read<CampusStore>();
    final count = store.locationsIn(section.id).length;
    final confirmed = await confirmDelete(
      context,
      title: 'Delete "${section.name}"?',
      message: switch (count) {
        0 => 'This section has no locations.',
        1 => 'Its 1 location will also be deleted.',
        _ => 'Its $count locations will also be deleted.',
      },
    );
    if (!confirmed) return;
    final error = await store.run((repo) => repo.deleteSection(section.id));
    if (context.mounted) showMessage(context, error ?? 'Section deleted');
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CampusStore>();
    return Scaffold(
      appBar: AppBar(title: const Text('Sections')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-section',
        onPressed: () => _create(context),
        icon: const Icon(Icons.add),
        label: const Text('Section'),
      ),
      body: store.sections.isEmpty
          ? const EmptyState(
              icon: Icons.category_outlined,
              message: 'No sections yet. Create your first section.',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
              itemCount: store.sections.length,
              itemBuilder: (context, i) {
                final section = store.sections[i];
                final count = store.locationsIn(section.id).length;
                return Card(
                  child: ListTile(
                    leading: SectionBadge(section: section),
                    title: Text(section.name),
                    subtitle: Text('$count location${count == 1 ? '' : 's'}'),
                    onTap: () =>
                        context.go(AppRoutes.locations(sectionId: section.id)),
                    trailing: PopupMenuButton<String>(
                      tooltip: 'Section options',
                      onSelected: (value) => value == 'rename'
                          ? _rename(context, section)
                          : _delete(context, section),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'rename', child: Text('Rename')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
