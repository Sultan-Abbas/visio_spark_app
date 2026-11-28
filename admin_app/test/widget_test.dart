import 'package:campus_navigator_admin/data/campus_store.dart';
import 'package:campus_navigator_admin/data/sample_repository.dart';
import 'package:campus_navigator_admin/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<CampusStore> pumpApp(WidgetTester tester) async {
  final store = CampusStore(SampleRepository());
  await store.load();
  await tester.pumpWidget(AdminApp(store: store));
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

    await tester.tap(find.byTooltip('Section options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Its 2 locations will also be deleted.'), findsOneWidget);
    expect(store.sections, hasLength(3));

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(store.sections, hasLength(2));
    expect(store.locations, hasLength(4));
  });
}
