import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/api_repository.dart';
import 'data/campus_repository.dart';
import 'data/campus_store.dart';
import 'data/sample_repository.dart';
import 'router.dart';
import 'theme.dart';

/// Run with `--dart-define=SAMPLE_DATA=true` to use built-in data
/// instead of the backend.
const _useSampleData = bool.fromEnvironment('SAMPLE_DATA');

CampusRepository _repository() =>
    _useSampleData ? SampleRepository() : ApiRepository();

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CampusStore(_repository())..load(),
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
