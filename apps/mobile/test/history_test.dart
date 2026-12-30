import 'package:carbonlite/core/failure.dart';
import 'package:carbonlite/features/log/log_rules.dart';
import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fakes.dart';

Future<void> _open(
  WidgetTester tester,
  FakeConsumption consumption, {
  api.Language language = api.Language.en,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final account = FakeAccount()
    ..profile = api.ProfileResponse(
      ageBand: api.AgeBand.n18plus,
      city: null,
      countryCode: 'TR',
      language: language,
      revision: 1,
      timezone: 'Europe/Istanbul',
      updatedAt: DateTime.utc(2026, 12, 16),
    );
  await tester.pumpWidget(
    testApp(
      await testOverrides(
        auth: FakeAuth(session: FakeAuth.user),
        account: account,
        consumption: consumption,
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _tap(tester, find.byIcon(Icons.edit_note_outlined));
  await _tap(tester, find.byIcon(Icons.history));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  // A long form builds its lower part only when it is scrolled to.
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) => tester
    .scrollUntilVisible(finder, 300, scrollable: find.byType(Scrollable).last);

api.FoodEntry _apple(double amount) => api.FoodEntry(
  foodKey: 'apple',
  meal: api.Meal.lunch,
  amount: amount,
  unit: api.FoodUnit.g,
);

DateTime _daysAgo(int days) =>
    DateTime.utc(2026, 12, 21).subtract(Duration(days: days));

/// Entry n was logged n days ago with an amount of n + 1 grams.
FakeConsumption _filled(int count) {
  final consumption = FakeConsumption();
  for (var n = 0; n < count; n++) {
    consumption.add('entry-$n', _apple(n + 1), day: _daysAgo(n));
  }
  return consumption;
}

void main() {
  test('eight days ago is no longer editable', () {
    expect(isEditable(_daysAgo(7), _daysAgo(0)), isTrue);
    expect(isEditable(_daysAgo(8), _daysAgo(0)), isFalse);
    // Logged in a calendar that is ahead of this one.
    expect(isEditable(_daysAgo(-1), _daysAgo(0)), isTrue);
  });

  testWidgets('loads page after page and names the end', (tester) async {
    final consumption = _filled(45)..pageSize = 20;
    await _open(tester, consumption);
    expect(consumption.historyRequests, [null]);
    expect(find.text('Mon, Dec 21, 2026'), findsOneWidget);
    expect(find.textContaining('1 g · Lunch'), findsWidgets);

    await _scrollTo(tester, find.textContaining('everything you logged'));
    expect(consumption.historyRequests, [null, '20', '40']);
    expect(find.textContaining('45 g · Lunch'), findsOneWidget);
  });

  testWidgets('groups a day under one heading and filters', (tester) async {
    final consumption = _filled(1)
      ..add('trip', api.TransportEntry(mode: 'bus', distanceKm: 9));
    await _open(tester, consumption);
    expect(find.text('Mon, Dec 21, 2026'), findsOneWidget);
    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('City bus'), findsOneWidget);

    await _tap(tester, find.widgetWithText(ChoiceChip, 'Transport'));
    expect(find.text('Apple'), findsNothing);
    expect(find.text('City bus'), findsOneWidget);
  });

  testWidgets('an old entry is read-only and can be deleted', (tester) async {
    final consumption = _filled(1)..add('old', _apple(333), day: _daysAgo(300));
    await _open(tester, consumption);
    await _tap(tester, find.textContaining('333 g'));

    expect(find.textContaining('older than seven days'), findsOneWidget);
    expect(find.text('333 g'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    expect(find.byType(TextField), findsNothing);

    await _tap(tester, find.text('Delete entry'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(find.text('History'), findsOneWidget);
    expect(find.textContaining('333 g'), findsNothing);
    expect(consumption.entries, hasLength(1));
  });

  testWidgets('an old car trip shows what was entered', (tester) async {
    final consumption = FakeConsumption()
      ..add(
        'old',
        api.TransportEntry(
          mode: 'car',
          distanceKm: 120,
          fuel: 'petrol',
          occupants: 3,
        ),
        day: _daysAgo(20),
        provenance: api.EntryProvenance.approximate,
      );
    await _open(tester, consumption);
    await _tap(tester, find.text('Car'));
    expect(find.text('Petrol'), findsOneWidget);
    // An unknown consumption is not shown as a number.
    expect(find.text("I don't know the fuel use"), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('This is an estimate'), findsOneWidget);
  });

  testWidgets('the seventh day still opens the form', (tester) async {
    final consumption = FakeConsumption()
      ..add('entry', _apple(70), day: _daysAgo(7));
    await _open(tester, consumption);
    await _tap(tester, find.text('Apple'));
    expect(find.text('Correct entry'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '80');
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(find.textContaining('80 g · Lunch'), findsOneWidget);
  });

  testWidgets('a deletion far down keeps the place', (tester) async {
    final consumption = _filled(45)..pageSize = 20;
    await _open(tester, consumption);
    await _scrollTo(tester, find.textContaining('30 g · Lunch'));
    await _tap(tester, find.textContaining('30 g · Lunch'));
    await _tap(tester, find.text('Delete entry'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(find.textContaining('30 g · Lunch'), findsNothing);
    expect(find.textContaining('31 g · Lunch'), findsOneWidget);
  });

  testWidgets('a failed page keeps the list and can be repeated', (
    tester,
  ) async {
    final consumption = _filled(12)..pageSize = 10;
    await _open(tester, consumption);
    consumption.historyFailure = AppFailure.network;
    await _scrollTo(tester, find.text('Try again'));
    expect(find.textContaining('Could not reach the server'), findsOneWidget);
    expect(find.textContaining('10 g · Lunch'), findsOneWidget);
    await _tap(tester, find.text('Try again'));
    await _scrollTo(tester, find.textContaining('everything you logged'));
    expect(find.textContaining('12 g · Lunch'), findsOneWidget);
  });

  testWidgets('a failed load is not an empty history', (tester) async {
    final consumption = _filled(1)..historyFailure = AppFailure.network;
    await _open(tester, consumption);
    expect(find.text('No entries yet.'), findsNothing);
    await _tap(tester, find.text('Try again'));
    expect(find.text('Apple'), findsOneWidget);
  });

  testWidgets('fits in Turkish at 2x text', (tester) async {
    final consumption = FakeConsumption()
      ..add('old', _apple(10), day: _daysAgo(30));
    await _open(tester, consumption, language: api.Language.tr, textScale: 2);
    expect(find.text('Geçmiş'), findsOneWidget);
    await _tap(tester, find.text('Elma'));
    expect(find.textContaining('yedi günden eski'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
