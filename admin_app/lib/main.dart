import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'data/campus_store.dart';
import 'data/sample_repository.dart';
import 'router.dart';
import 'theme.dart';

void main() {
  // Swap SampleRepository for the backend implementation when it is ready.
  runApp(AdminApp(store: CampusStore(SampleRepository())..load()));
}

class AdminApp extends StatefulWidget {
  const AdminApp({super.key, required this.store});

  final CampusStore store;

  @override
  State<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends State<AdminApp> {
  late final GoRouter _router = buildRouter(widget.store);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Campus Navigator Admin',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    routerConfig: _router,
  );
}
