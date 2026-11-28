import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/campus_store.dart';
import '../search.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/error_view.dart';
import '../widgets/location_tile.dart';

/// The Search tab: one field, results as you type.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CampusStore>();
    if (dataNotReady(store) case final page?) return page;
    final text = Theme.of(context).textTheme;
    final q = _query.text.trim();
    final results = searchLocations(store.locations, store.sections, q);

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _query,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Room number, teacher, lab or building',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(_query.clear),
                      ),
              ),
            ),
          ),
          Expanded(
            child: q.isEmpty
                ? ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      Text(
                        'Try searching for',
                        style: text.labelLarge?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final hint in [
                            ...store.sections.take(3).map((s) => s.name),
                            ...store.locations
                                .map((l) => l.roomNumber)
                                .where((r) => r.isNotEmpty)
                                .take(3),
                          ])
                            ActionChip(
                              label: Text(hint),
                              onPressed: () => setState(() {
                                _query.text = hint;
                              }),
                            ),
                        ],
                      ),
                    ],
                  )
                : results.isEmpty
                ? EmptyState(
                    icon: Icons.search_off,
                    message:
                        'No results for "$q". '
                        'Try a room number, a teacher\'s name or a building.',
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6, left: 4),
                        child: Text(
                          '${results.length} result'
                          '${results.length == 1 ? '' : 's'}',
                          style: text.labelLarge?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                      for (final location in results)
                        LocationTile(location: location),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
