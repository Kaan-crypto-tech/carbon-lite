import 'package:carbonlite/core/failure.dart';
import 'package:carbonlite/features/log/routine_suggestions.dart';
import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fakes.dart';

// The fake clock says Monday, 21 December 2026.
final _today = DateTime.utc(2026, 12, 21);

Future<void> _open(
  WidgetTester tester, {
  FakeConsumption? consumption,
  FakeRoutines? routines,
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
        routines: routines,
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _tap(tester, find.byIcon(Icons.edit_note_outlined));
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

final _save = find.widgetWithText(FilledButton, 'Save');

api.FoodEntry _apple([double amount = 200]) => api.FoodEntry(
  foodKey: 'apple',
  meal: api.Meal.breakfast,
  amount: amount,
  unit: api.FoodUnit.g,
);

api.RoutineTransport _bus(double km) => api.RoutineTransport(
  mode: 'bus',
  distanceKm: km,
  fuel: null,
  consumption: null,
  occupants: null,
  flight: null,
  insteadOf: null,
);

void main() {
  test('suggests only open routines of the weekday', () {
    final routines = FakeRoutines()
      ..add('monday', 'a', food: _apple(), weekdays: [1])
      ..add('tuesday', 'b', food: _apple(), weekdays: [2])
      ..add('favourite', 'c', food: _apple())
      ..add('new', 'd', food: _apple(), weekdays: [1], createdAt: _today);
    List<String> ids(DateTime day, [FakeConsumption? log]) => [
      for (final routine in suggestionsFor(day, routines.stored, {
        for (final entry in log?.entries ?? const []) ?entry.routineId,
      }))
        routine.id,
    ];
    expect(ids(_today), ['monday', 'new']);
    // A routine is not suggested for days before it existed.
    expect(ids(_today.subtract(const Duration(days: 7))), ['monday']);
    final log = FakeConsumption()..add('x', _apple(), routineId: 'monday');
    expect(ids(_today, log), ['new']);
  });

  testWidgets('a suggestion counts only after one tap', (tester) async {
    final consumption = FakeConsumption();
    final routines = FakeRoutines()
      ..add(
        'r1',
        'My breakfast',
        food: _apple(),
        weekdays: [1, 2],
        provenance: api.EntryProvenance.approximate,
      );
    await _open(tester, consumption: consumption, routines: routines);
    expect(find.text('Usual for this day'), findsOneWidget);
    expect(find.textContaining('not counted'), findsOneWidget);
    expect(find.text('Apple · 200 g · Breakfast'), findsOneWidget);
    expect(consumption.creates, isEmpty);

    await _tap(tester, _save);
    final sent = consumption.creates.single;
    expect(sent.routineId, 'r1');
    expect(sent.provenance, api.EntryProvenance.approximate);
    expect(sent.toJson()['local_date'], '2026-12-21');
    expect(find.text('Usual for this day'), findsNothing);
    expect(find.text('Apple'), findsOneWidget);
  });

  testWidgets('a lost answer is repeated, not logged twice', (tester) async {
    final consumption = FakeConsumption()
      ..failure = AppFailure.network
      ..failAfterSaving = true;
    final routines = FakeRoutines()
      ..add('r1', 'Way to school', transport: _bus(4), weekdays: [1]);
    await _open(tester, consumption: consumption, routines: routines);
    await _tap(tester, _save);
    // The waiting entry answers the suggestion and is sent again by itself.
    expect(find.text('Usual for this day'), findsNothing);
    final [first, second] = consumption.creates;
    expect(second.id, first.id);
    expect(second.operationId, first.operationId);
    expect(consumption.entries, hasLength(1));
  });

  testWidgets('a suggestion can be changed before it is logged', (
    tester,
  ) async {
    final consumption = FakeConsumption();
    final routines = FakeRoutines()
      ..add('r1', 'My breakfast', food: _apple(), weekdays: [1]);
    await _open(tester, consumption: consumption, routines: routines);
    await _tap(tester, find.text('Edit'));
    expect(find.text('200'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '150');
    await _tap(tester, _save);
    expect(consumption.creates.single.food!.amount, 150);
    expect(consumption.creates.single.routineId, 'r1');
    expect(find.text('Usual for this day'), findsNothing);
    // The routine itself keeps its amount.
    expect(routines.stored.single.food!.amount, 200);
  });

  testWidgets('an entry becomes a routine', (tester) async {
    final consumption = FakeConsumption()..add('entry', _apple(120));
    final routines = FakeRoutines();
    await _open(tester, consumption: consumption, routines: routines);
    await _tap(tester, find.text('Apple'));
    await _tap(tester, find.text('Add to favourites'));
    expect(find.text('Apple · 120 g · Breakfast'), findsOneWidget);
    await _tap(tester, _save);
    expect(find.textContaining('Enter a name'), findsOneWidget);
    expect(routines.creates, isEmpty);

    await tester.enterText(find.byType(TextField), '  Snack ');
    await _tap(tester, find.widgetWithText(FilterChip, 'Wed'));
    await _tap(tester, find.widgetWithText(FilterChip, 'Mon'));
    await _tap(tester, _save);
    final sent = routines.creates.single;
    expect(sent.name, 'Snack');
    expect(sent.weekdays, [1, 3]);
    expect(sent.food!.amount, 120);
    // Saving a favourite logs nothing.
    expect(consumption.creates, isEmpty);
  });

  testWidgets('a favourite opens a filled form and is not an answer', (
    tester,
  ) async {
    final consumption = FakeConsumption();
    final routines = FakeRoutines()..add('f', 'Bus home', transport: _bus(12));
    await _open(tester, consumption: consumption, routines: routines);
    expect(find.text('Usual for this day'), findsNothing);
    await _tap(tester, find.byIcon(Icons.star_outline));
    await _tap(tester, find.text('Bus home'));
    expect(find.text('Add trip'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    await _tap(tester, _save);
    final sent = consumption.creates.single;
    expect(sent.transport!.distanceKm, 12);
    expect(sent.routineId, isNull);
    expect(find.textContaining('12 km'), findsOneWidget);
  });

  testWidgets('a favourite is created, changed and deleted', (tester) async {
    final routines = FakeRoutines();
    final consumption = FakeConsumption();
    await _open(tester, routines: routines, consumption: consumption);
    await _tap(tester, find.byIcon(Icons.star_outline));
    expect(find.textContaining('Nothing saved yet'), findsOneWidget);
    await _tap(tester, find.text('New trip favourite'));
    // No day is asked for: this is not an entry.
    expect(find.text('Date'), findsNothing);
    await _tap(
      tester,
      find.byWidgetPredicate((w) => w is DropdownButtonFormField),
    );
    await _tap(tester, find.text('City bus').last);
    await tester.enterText(
      find.widgetWithText(TextField, 'Distance (km)'),
      '7',
    );
    await _tap(tester, _save);
    await tester.enterText(find.byType(TextField), 'Gym');
    await _tap(tester, _save);
    expect(find.text('Gym'), findsOneWidget);

    await _tap(tester, find.byTooltip('Edit favourite'));
    await _tap(tester, find.widgetWithText(ListTile, 'Entry'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Distance (km)'),
      '8',
    );
    await _tap(tester, _save);
    routines.failure = AppFailure.network;
    await _tap(tester, _save);
    expect(find.textContaining('Could not reach the server'), findsOneWidget);
    await _tap(tester, _save);
    final [first, second] = routines.updates;
    expect(second.operationId, first.operationId);
    expect(second.transport!.distanceKm, 8);
    expect(find.text('City bus · 8 km'), findsOneWidget);

    await _tap(tester, find.byTooltip('Edit favourite'));
    await _tap(tester, find.text('Delete favourite'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(routines.stored, isEmpty);
    expect(consumption.creates, isEmpty);
  });

  testWidgets('an old entry can be repeated today', (tester) async {
    final consumption = FakeConsumption()
      ..add('old', _apple(90), day: DateTime.utc(2026, 10, 1));
    await _open(tester, consumption: consumption);
    await _tap(tester, find.byIcon(Icons.history));
    await _tap(tester, find.text('Apple'));
    await _tap(tester, find.text('Repeat'));
    expect(find.text('90'), findsOneWidget);
    await _tap(tester, _save);
    final sent = consumption.creates.single;
    expect(sent.id, isNot('old'));
    expect(sent.toJson()['local_date'], '2026-12-21');
    expect(consumption.entries, hasLength(2));
  });

  testWidgets('routines that fail to load do not hide the log', (tester) async {
    final consumption = FakeConsumption()..add('entry', _apple());
    final routines = FakeRoutines()..listFailure = AppFailure.network;
    await _open(tester, consumption: consumption, routines: routines);
    expect(find.text('Your routines could not be loaded.'), findsOneWidget);
    expect(find.text('Apple'), findsOneWidget);
  });

  testWidgets('fits in Turkish at 2x text', (tester) async {
    final routines = FakeRoutines()
      ..add('r1', 'Okul yolu', transport: _bus(4), weekdays: [1, 2, 3, 4, 5]);
    await _open(
      tester,
      routines: routines,
      language: api.Language.tr,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    await _tap(tester, find.byIcon(Icons.star_outline));
    await _tap(tester, find.byIcon(Icons.edit_outlined));
    expect(find.text('Favoriyi düzenle'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
