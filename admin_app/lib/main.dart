import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'auth/auth_controller.dart';
import 'data/api_repository.dart';
import 'data/campus_repository.dart';
import 'data/campus_store.dart';
import 'data/sample_repository.dart';
import 'router.dart';
import 'theme.dart';
import 'theme_controller.dart';

/// Run with `--dart-define=SAMPLE_DATA=true` to use built-in data
/// instead of the backend (no sign-in then).
const _useSampleData = bool.fromEnvironment('SAMPLE_DATA');

void main() {
  // A crashed screen is blank in release builds; show what went wrong instead.
  ErrorWidget.builder = (details) => Material(
    color: const Color(0xFFFFF1EE),
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Something went wrong on this screen.'
          '\n\n'
          '${details.exceptionAsString()}',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFB42318), fontSize: 14),
        ),
      ),
    ),
  );
  final auth = _useSampleData
      ? AuthController.offline()
      : (AuthController()..restore());
  final CampusRepository repository = _useSampleData
      ? SampleRepository()
      : ApiRepository(token: () => auth.token, onUnauthorized: auth.expire);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(create: (_) => CampusStore(repository)..load()),
        ChangeNotifierProvider(create: (_) => ThemeController()),
      ],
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
  late final GoRouter _router = buildRouter(context.read<AuthController>());

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeController>().mode;
    return MaterialApp.router(
      title: 'Campus Navigator Admin',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: mode,
      // Colours switch at once; no cross-fade between the two palettes.
      themeAnimationDuration: Duration.zero,
      routerConfig: _router,
      builder: (context, child) {
        final brightness = Theme.of(context).brightness;
        AppColors.useDark(brightness == Brightness.dark);
        // Rebuild every page so widgets that read AppColors pick up the mode.
        return KeyedSubtree(key: ValueKey(brightness), child: child!);
      },
    );
  }
}
