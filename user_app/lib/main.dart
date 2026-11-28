import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'data/campus_store.dart';
import 'data/sample_repository.dart';
import 'router.dart';
import 'theme.dart';

void main() {
  // Swap SampleRepository for the backend implementation when it is ready.
  runApp(UserApp(store: CampusStore(SampleRepository())..load()));
}

class UserApp extends StatefulWidget {
  const UserApp({super.key, required this.store});

  final CampusStore store;

  @override
  State<UserApp> createState() => _UserAppState();
}

class _UserAppState extends State<UserApp> {
  late final GoRouter _router = buildRouter(widget.store);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Campus Navigator',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    routerConfig: _router,
  );
}
