import 'package:flutter/material.dart';

import 'data/campus_store.dart';
import 'data/sample_repository.dart';
import 'screens/home_screen.dart';
import 'theme.dart';
import 'widgets/double_back_to_exit.dart';

void main() {
  // Swap SampleRepository for the backend implementation when it is ready.
  runApp(UserApp(store: CampusStore(SampleRepository())..load()));
}

class UserApp extends StatelessWidget {
  const UserApp({super.key, required this.store});

  final CampusStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Campus Navigator',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    home: DoubleBackToExit(child: HomeScreen(store: store)),
  );
}
