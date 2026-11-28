import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/campus_store.dart';
import 'data/sample_repository.dart';
import 'router.dart';
import 'theme.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      // Swap SampleRepository for the backend implementation when it is ready.
      create: (_) => CampusStore(SampleRepository())..load(),
      child: const AdminApp(),
    ),
  );
}

class AdminApp extends StatefulWidget {
  const AdminApp({super.key});

  @override
  State<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends State<AdminApp> {
  final GoRouter _router = buildRouter();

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
