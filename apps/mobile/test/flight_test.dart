import 'package:carbonlite/core/failure.dart';
import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fakes.dart';

Future<void> _open(
  WidgetTester tester,
  FakeConsumption consumption, {
  bool surveyCar = false,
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
  final onboarding = FakeOnboarding();
  if (surveyCar) {
    onboarding.current = api.SurveyResponse(
      id: 'response',
      definitionId: 'survey-v1',
      surveyKey: 'onboarding',
      version: 1,
      submittedAt: DateTime.utc(2026, 12, 17),
      answers: [
        api.Answer(questionKey: 'car.fuel', choice: 'petrol'),
        api.Answer(questionKey: 'car.consumption_litres', number: 6.5),
        api.Answer(questionKey: 'car.occupancy', number: 4),
      ],
    );
  }
  await tester.pumpWidget(
    testApp(
      await testOverrides(
        auth: FakeAuth(session: FakeAuth.user),
        account: account,
        consumption: consumption,
        onboarding: onboarding,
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

Finder _dropdown(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((w) => w is DropdownButtonFormField),
);

Future<void> _choose(WidgetTester tester, String label, String option) async {
  await _tap(tester, _dropdown(label));
  await _tap(tester, find.text(option).last);
}

Future<void> _airport(WidgetTester tester, String label, String query) async {
  await _tap(tester, find.widgetWithText(ListTile, label));
  await tester.enterText(find.byType(TextField), query);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
  await _tap(tester, find.byType(ListTile).first);
}

final _save = find.widgetWithText(FilledButton, 'Save');
const _instead = 'How would you have travelled otherwise? (optional)';

Map<String, Object?> _given(Map<String, dynamic> json) => {
  for (final field in json.entries)
    if (field.value != null) field.key: field.value,
};

void main() {
  testWidgets('a flight sends its airports and no distance', (tester) async {
    final consumption = FakeConsumption();
    await _open(tester, consumption);
    await _tap(tester, find.text('Add trip'));
    await _choose(tester, 'How did you travel?', 'Plane');
    expect(find.text('Distance (km)'), findsNothing);
    expect(find.textContaining('condensation trails'), findsOneWidget);

    await _tap(tester, _save);
    expect(find.text('Choose the cabin class'), findsOneWidget);
    expect(consumption.creates, isEmpty);

    await _airport(tester, 'From', 'istanbul');
    await _airport(tester, 'To', 'esb');
    // Only what is offered on a domestic flight.
    await _tap(tester, _dropdown('Cabin class'));
    expect(find.text('First'), findsNothing);
    await _tap(tester, find.text('Economy').last);
    await _tap(tester, _save);

    final sent = consumption.creates.single.transport!;
    expect(sent.distanceKm, isNull);
    expect(sent.flight!.toJson(), {
      'origin': 'IST',
      'destination': 'ESB',
      'cabin': 'economy',
    });
    expect(find.textContaining('IST → ESB · 381 km'), findsOneWidget);
  });

  testWidgets('a class that a new route lacks must be chosen again', (
    tester,
  ) async {
    final consumption = FakeConsumption()
      ..add(
        'flight',
        api.TransportEntry(
          mode: 'plane',
          flight: api.FlightEntry(
            origin: 'IST',
            destination: 'LHR',
            cabin: 'first',
          ),
        ),
      );
    await _open(tester, consumption);
    await _tap(tester, find.text('Plane'));
    expect(find.text('Istanbul (IST)'), findsOneWidget);
    expect(find.text('First'), findsOneWidget);

    await _airport(tester, 'To', 'esb');
    await _tap(tester, _save);
    expect(find.text('Choose the cabin class'), findsOneWidget);
    await _airport(tester, 'To', 'ist');
    expect(find.text('Choose two different airports'), findsOneWidget);
    await _tap(tester, _save);
    expect(consumption.updates, isEmpty);
  });

  testWidgets('the search waits, reports nothing found and can be repeated', (
    tester,
  ) async {
    final consumption = FakeConsumption();
    await _open(tester, consumption);
    await _tap(tester, find.text('Add trip'));
    await _choose(tester, 'How did you travel?', 'Plane');
    await _tap(tester, find.widgetWithText(ListTile, 'From'));

    await tester.enterText(find.byType(TextField), 'l');
    await tester.pump(const Duration(seconds: 1));
    expect(consumption.searches, isEmpty);
    for (final text in ['lo', 'lon', 'lond']) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 400));
    expect(consumption.searches, ['lond']);
    expect(find.text('London (LHR)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('No airport matches.'), findsOneWidget);

    consumption.searchFailure = AppFailure.network;
    await tester.enterText(find.byType(TextField), 'esb');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('No airport matches.'), findsNothing);
    await _tap(tester, find.text('Try again'));
    expect(find.text('Ankara (ESB)'), findsOneWidget);
  });

  testWidgets('a walk is compared without changing its result', (tester) async {
    final consumption = FakeConsumption()
      ..result = api.EstimatedResult(
        status: api.ResultStatus.calculated,
        method: api.CalculationMethod.noOperationalEmissions,
        kgCo2e: 0,
        reason: null,
        factor: null,
        methodVersion: 1,
        calculatedAt: DateTime.utc(2026, 12, 21),
      )
      ..comparison = api.Comparison(
        status: api.ResultStatus.calculated,
        kgCo2e: 1.5,
        reason: null,
        factor: api.FactorReference(
          key: 'synthetic',
          version: 1,
          source_: 'Synthetic source',
          geography: 'Nowhere',
          referenceYear: 2000,
          limitations: 'Invented for tests',
        ),
      );
    await _open(tester, consumption);
    await _tap(tester, find.text('Add trip'));
    await _choose(tester, 'How did you travel?', 'Walking');
    await tester.enterText(
      find.widgetWithText(TextField, 'Distance (km)'),
      '5',
    );
    // Without a car in the survey, none is offered.
    await _tap(tester, _dropdown(_instead));
    expect(find.text('Car'), findsNothing);
    await _tap(tester, find.text('City bus').last);
    await _tap(tester, _save);

    final sent = consumption.creates.single.transport!;
    expect(_given(sent.insteadOf!.toJson()), {'mode': 'bus'});
    expect(find.textContaining('No fuel emissions'), findsOneWidget);
    expect(
      find.textContaining('City bus instead: ≈ 1.5 kg CO₂e (estimate)'),
      findsOneWidget,
    );

    await _tap(tester, find.text('Walking'));
    await tester.scrollUntilVisible(
      find.textContaining('not subtracted'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Synthetic source'), findsOneWidget);
    // It can be taken away again.
    await tester.scrollUntilVisible(
      _dropdown(_instead),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await _choose(tester, _instead, 'No comparison');
    await tester.scrollUntilVisible(
      _save,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await _tap(tester, _save);
    expect(consumption.updates.single.transport!.insteadOf, isNull);

    // Home counts the walk as zero, with nothing deducted or added.
    await _tap(tester, find.byIcon(Icons.home_outlined));
    expect(find.text('≈ 0 kg CO₂e (estimate)'), findsWidgets);
  });

  testWidgets('the car comes from the survey, with one person', (tester) async {
    final consumption = FakeConsumption();
    await _open(tester, consumption, surveyCar: true);
    await _tap(tester, find.text('Add trip'));
    await _choose(tester, 'How did you travel?', 'Walking');
    await _choose(tester, _instead, 'Car');
    expect(find.textContaining('with only you in it'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Distance (km)'),
      '5',
    );
    await _tap(tester, _save);
    final sent = consumption.creates.single.transport!;
    expect(_given(sent.insteadOf!.toJson()), {
      'mode': 'car',
      'fuel': 'petrol',
      'consumption': 6.5,
    });
    expect(sent.occupants, isNull);
  });

  testWidgets('another mode drops the comparison', (tester) async {
    final consumption = FakeConsumption();
    await _open(tester, consumption);
    await _tap(tester, find.text('Add trip'));
    await _choose(tester, 'How did you travel?', 'Walking');
    await _choose(tester, _instead, 'City bus');
    await _choose(tester, 'How did you travel?', 'Motorcycle');
    await tester.enterText(
      find.widgetWithText(TextField, 'Distance (km)'),
      '5',
    );
    await _tap(tester, _save);
    expect(consumption.creates.single.transport!.insteadOf, isNull);
  });

  testWidgets('an old flight is shown as text', (tester) async {
    final consumption = FakeConsumption()
      ..add(
        'old',
        api.TransportEntry(
          mode: 'plane',
          flight: api.FlightEntry(
            origin: 'IST',
            destination: 'LHR',
            cabin: 'business',
          ),
        ),
        day: DateTime.utc(2026, 11, 1),
      );
    await _open(tester, consumption);
    await _tap(tester, find.byIcon(Icons.history));
    await _tap(tester, find.text('Plane'));
    expect(find.text('Istanbul (IST)'), findsOneWidget);
    expect(find.text('London (LHR)'), findsOneWidget);
    expect(find.text('Business'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('fits in Turkish at 2x text', (tester) async {
    final consumption = FakeConsumption();
    await _open(tester, consumption, language: api.Language.tr, textScale: 2);
    await _tap(tester, find.text('Yolculuk ekle'));
    await _choose(tester, 'Nasıl gittin?', 'Uçak');
    expect(find.text('Kalkış'), findsOneWidget);
    await _tap(tester, find.widgetWithText(ListTile, 'Kalkış'));
    expect(tester.takeException(), isNull);
  });
}
