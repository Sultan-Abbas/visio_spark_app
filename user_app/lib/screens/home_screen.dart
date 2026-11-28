import 'package:flutter/material.dart';

import '../data/campus_store.dart';
import '../search.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/location_tile.dart';
import 'section_screen.dart';

/// Sections to browse, with a search bar that replaces them with results.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final CampusStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();

  CampusStore get _store => widget.store;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Widget _sections() {
    if (_store.sections.isEmpty) {
      return const EmptyState(
        icon: Icons.category_outlined,
        message: 'No sections have been added yet.',
      );
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      itemCount: _store.sections.length,
      itemBuilder: (context, i) {
        final section = _store.sections[i];
        final count = _store.locationsIn(section.id).length;
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: sectionColor(section),
              foregroundColor: Colors.white,
              child: Icon(sectionIcon(section)),
            ),
            title: Text(section.name),
            subtitle: Text('$count location${count == 1 ? '' : 's'}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    SectionScreen(store: _store, sectionId: section.id),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _results() {
    final results = searchLocations(
      _store.locations,
      _store.sections,
      _search.text,
    );
    if (results.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        message:
            'No results for "${_search.text.trim()}". '
            'Try a room, teacher or facility name.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      children: [
        for (final location in results)
          LocationTile(store: _store, location: location),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Campus Navigator')),
    body: ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        if (_store.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (_store.loadError != null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_store.loadError!),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _store.load,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search room, teacher or facility',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(_search.clear),
                        ),
                ),
              ),
            ),
            Expanded(
              child: _search.text.trim().isEmpty
                  ? RefreshIndicator(onRefresh: _store.load, child: _sections())
                  : _results(),
            ),
          ],
        );
      },
    ),
  );
}
