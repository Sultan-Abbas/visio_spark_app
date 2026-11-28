import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/campus_store.dart';
import 'data/sample_repository.dart';
import 'recent_places.dart';
import 'router.dart';
import 'theme.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        // Swap SampleRepository for the backend implementation when ready.
        ChangeNotifierProvider(
          create: (_) => CampusStore(SampleRepository())..load(),
        ),
        ChangeNotifierProvider(create: (_) => RecentPlaces()),
      ],
      child: const UserApp(),
    ),
  );
}

class UserApp extends StatefulWidget {
  const UserApp({super.key});

  @override
  State<UserApp> createState() => _UserAppState();
}

class _UserAppState extends State<UserApp> {
  final GoRouter _router = buildRouter();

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
