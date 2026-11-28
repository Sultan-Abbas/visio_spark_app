import 'package:flutter/material.dart';

import 'data/campus_store.dart';
import 'data/sample_repository.dart';
import 'screens/home_screen.dart';
import 'theme.dart';
import 'widgets/double_back_to_exit.dart';

void main() {
  // Swap SampleRepository for the backend implementation when it is ready.
  runApp(AdminApp(store: CampusStore(SampleRepository())..load()));
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key, required this.store});

  final CampusStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Campus Navigator Admin',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    home: DoubleBackToExit(child: HomeScreen(store: store)),
  );
}
