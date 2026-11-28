import 'package:flutter/material.dart';

import '../data/campus_store.dart';
import 'sections_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final CampusStore store;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      if (store.loading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (store.loadError != null) {
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(store.loadError!),
                const SizedBox(height: 12),
                FilledButton(onPressed: store.load, child: const Text('Retry')),
              ],
            ),
          ),
        );
      }
      return SectionsScreen(store: store);
    },
  );
}
