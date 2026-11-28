import 'package:campus_navigator_admin/auth/auth_controller.dart';
import 'package:campus_navigator_admin/coordinates.dart';
import 'package:campus_navigator_admin/data/campus_store.dart';
import 'package:campus_navigator_admin/data/sample_repository.dart';
import 'package:campus_navigator_admin/main.dart';
import 'package:campus_navigator_admin/theme_controller.dart';
import 'package:campus_navigator_admin/widgets/campus_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Future<CampusStore> pumpApp(WidgetTester tester) async {
  CampusMap.loadTiles = false;
  final store = CampusStore(SampleRepository());
  await store.load();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: store),
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(create: (_) => AuthController.offline()),
      ],
      child: const AdminApp(),
    ),
  );
  await tester.pumpAndSettle();
  // The app opens on the Dashboard; most tests start from Sections.
  await tester.tap(find.byIcon(Icons.category_outlined));
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('creates a section from the dropdown', (tester) async {
    final store = await pumpApp(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(store.sections.last.name, 'Examination Halls');
    expect(find.text('Examination Halls'), findsOneWidget);
  });

  testWidgets('deleting a section asks first and removes its locations', (
    tester,
  ) async {
    final store = await pumpApp(tester);

    await tester.tap(find.byTooltip('Delete section').first);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Its 2 locations and routes will be removed.'),
      findsOneWidget,
    );
    expect(store.sections, hasLength(3));

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(store.sections, hasLength(2));
    expect(store.locations, hasLength(4));
  });

  testWidgets('adds a location to the opened section', (tester) async {
    final store = await pumpApp(tester);

    await tester.tap(find.text('Labs'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    Future<void> fill(String label, String text) =>
        tester.enterText(find.widgetWithText(TextFormField, label), text);
    await fill('Name *', 'Network Lab');
    await fill('Building *', 'Block B');
    await fill('Room number', 'L-09');
    await fill('Coordinates *', '33.744100,72.786400');
    await tester.ensureVisible(find.text('Save location'));
    await tester.tap(find.text('Save location'));
    await tester.pumpAndSettle();

    expect(store.locationsIn('labs'), hasLength(3));
    expect(find.text('Network Lab'), findsOneWidget);
  });

  testWidgets('dashboard shows totals and locations needing a route', (
    tester,
  ) async {
    CampusMap.loadTiles = false;
    final store = CampusStore(SampleRepository());
    await store.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: store),
          ChangeNotifierProvider(create: (_) => ThemeController()),
          ChangeNotifierProvider(create: (_) => AuthController.offline()),
        ],
        child: const AdminApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('${store.sections.length}'), findsOneWidget);
    expect(find.text('Routes recorded'), findsOneWidget);
    expect(find.text('+ Section'), findsOneWidget);
    expect(find.text('Record route'), findsOneWidget);
  });

  test('parses Google Maps coordinates and rejects bad input', () {
    expect(parseCoordinates('33.744049,72.786442')?.latitude, 33.744049);
    expect(parseCoordinates('(33.7, 72.7)')?.longitude, 72.7);
    expect(parseCoordinates('33.7'), isNull);
    expect(parseCoordinates('200, 72'), isNull);
    expect(parseCoordinates('NaN, NaN'), isNull);
  });

  testWidgets('the theme button switches to dark mode and back', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(
      Theme.of(tester.element(find.text('Sections').first)).brightness,
      Brightness.light,
    );

    await tester.tap(find.byTooltip('Dark mode'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Sections').first)).brightness,
      Brightness.dark,
    );

    await tester.tap(find.byTooltip('Light mode'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Dark mode'), findsOneWidget);
  });
}
