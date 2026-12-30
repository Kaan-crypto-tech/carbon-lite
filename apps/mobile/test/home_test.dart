import 'package:carbonlite/core/failure.dart';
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

api.EstimatedResult _kg(double kg) => api.EstimatedResult(
  status: api.ResultStatus.calculated,
  method: api.CalculationMethod.emissionFactor,
  kgCo2e: kg,
  reason: null,
  factor: api.FactorReference(
    key: 'synthetic',
    version: 1,
    source_: 'Synthetic source',
    geography: 'Nowhere',
    referenceYear: 2000,
    limitations: 'Invented for tests',
  ),
  methodVersion: 1,
  calculatedAt: DateTime.utc(2026, 12, 21),
);

final _apple = api.FoodEntry(
  foodKey: 'apple',
  meal: api.Meal.lunch,
  amount: 200,
  unit: api.FoodUnit.g,
);
final _bus = api.TransportEntry(mode: 'bus', distanceKm: 10);

void main() {
  testWidgets('an empty day is unknown and shows no number', (tester) async {
    await _open(tester, FakeConsumption());
    expect(find.textContaining('unknown, not zero'), findsOneWidget);
    expect(find.text('No entries'), findsNWidgets(2));
    expect(find.textContaining('CO₂e'), findsNothing);
    expect(
      find.textContaining('Counts only the food and trips'),
      findsOneWidget,
    );
  });

  testWidgets('shows the total, shares and sources', (tester) async {
    final consumption = FakeConsumption()
      ..result = _kg(1)
      ..add('apple', _apple, provenance: api.EntryProvenance.approximate)
      ..result = _kg(3)
      ..add('bus', _bus);
    await _open(tester, consumption);
    expect(find.text('Total of your entries'), findsOneWidget);
    expect(find.text('≈ 4 kg CO₂e (estimate)'), findsOneWidget);
    expect(find.text('25% of the total'), findsOneWidget);
    expect(find.text('75% of the total'), findsOneWidget);
    expect(find.text('1 entry uses an amount you estimated.'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('How this is estimated'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await _tap(tester, find.text('How this is estimated'));
    await tester.scrollUntilVisible(
      find.text('Source: Synthetic source (Nowhere, 2000)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Source: Synthetic source (Nowhere, 2000)'),
      findsOneWidget,
    );
  });

  testWidgets('a partial total says what it leaves out', (tester) async {
    final consumption = FakeConsumption()
      ..result = _kg(1)
      ..add('apple', _apple)
      ..result = FakeConsumption.unknownResult
      ..add('bus', _bus);
    await _open(tester, consumption);
    expect(find.text('Partial total'), findsOneWidget);
    expect(find.text('≈ 1 kg CO₂e (estimate)'), findsOneWidget);
    expect(
      find.textContaining('1 of 2 entries could not be calculated'),
      findsOneWidget,
    );
    expect(find.text('1 × Cannot be calculated yet'), findsOneWidget);
    // A share of an incomplete total would mislead.
    expect(find.textContaining('of the total'), findsNothing);
  });

  testWidgets('without any result there is no number', (tester) async {
    await _open(tester, FakeConsumption()..add('bus', _bus));
    expect(find.text('No total yet'), findsOneWidget);
    expect(find.textContaining('CO₂e'), findsNothing);
  });

  testWidgets('adding from Home updates the total', (tester) async {
    final consumption = FakeConsumption()..result = _kg(2);
    await _open(tester, consumption);
    await _tap(tester, find.text('Add trip'));
    await _tap(
      tester,
      find.byWidgetPredicate((w) => w is DropdownButtonFormField),
    );
    await _tap(tester, find.text('City bus').last);
    await tester.enterText(
      find.widgetWithText(TextField, 'Distance (km)'),
      '10',
    );
    await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
    expect(find.text('Your footprint overview'), findsOneWidget);
    expect(find.text('≈ 2 kg CO₂e (estimate)'), findsOneWidget);
  });

  testWidgets('a deletion on the Log tab changes Home', (tester) async {
    final consumption = FakeConsumption()
      ..result = _kg(2)
      ..add('apple', _apple);
    await _open(tester, consumption);
    expect(find.text('≈ 2 kg CO₂e (estimate)'), findsOneWidget);
    // The category leads to the entries behind it.
    await _tap(tester, find.widgetWithText(ListTile, 'Food'));
    await _tap(tester, find.text('Apple'));
    await _tap(tester, find.text('Delete entry'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    await _tap(tester, find.byIcon(Icons.home_outlined));
    expect(find.textContaining('unknown, not zero'), findsOneWidget);
  });

  testWidgets('earlier days have their own total', (tester) async {
    final consumption = FakeConsumption()
      ..result = _kg(5)
      ..add('apple', _apple, day: DateTime.utc(2026, 12, 20));
    await _open(tester, consumption);
    expect(find.textContaining('CO₂e'), findsNothing);
    await _tap(tester, find.byTooltip('Previous day'));
    expect(find.text('≈ 5 kg CO₂e (estimate)'), findsOneWidget);
  });

  testWidgets('a failed load is not an empty day', (tester) async {
    final consumption = FakeConsumption()
      ..add('bus', _bus)
      ..footprintFailure = AppFailure.network;
    await _open(tester, consumption);
    expect(find.textContaining('Could not reach the server'), findsOneWidget);
    expect(find.textContaining('unknown, not zero'), findsNothing);
    consumption.footprintFailure = null;
    await _tap(tester, find.text('Try again'));
    expect(find.text('No total yet'), findsOneWidget);
  });

  testWidgets('fits in Turkish at 2x text', (tester) async {
    final consumption = FakeConsumption()
      ..result = _kg(1.25)
      ..add('apple', _apple)
      ..result = FakeConsumption.unknownResult
      ..add('bus', _bus);
    await _open(tester, consumption, language: api.Language.tr, textScale: 2);
    expect(find.text('Kısmi toplam'), findsOneWidget);
    expect(find.text('≈ 1,3 kg CO₂e (tahmin)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
