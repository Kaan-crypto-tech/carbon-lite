import 'package:carbonlite/features/log/log_rules.dart';
import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fakes.dart';

FakeAccount _account(api.Language language) =>
    FakeAccount()
      ..profile = api.ProfileResponse(
        ageBand: api.AgeBand.n18plus,
        city: null,
        countryCode: 'TR',
        language: language,
        revision: 1,
        timezone: 'Europe/Istanbul',
        updatedAt: DateTime.utc(2026, 12, 16),
      );

Future<void> _openLog(
  WidgetTester tester,
  FakeConsumption consumption, {
  FakeOnboarding? onboarding,
  api.Language language = api.Language.en,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    testApp(
      await testOverrides(
        auth: FakeAuth(session: FakeAuth.user),
        account: _account(language),
        consumption: consumption,
        onboarding: onboarding,
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.edit_note_outlined));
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

Future<void> _choose(WidgetTester tester, String label, String option) async {
  await _tap(
    tester,
    find.ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate((w) => w is DropdownButtonFormField),
    ),
  );
  await _tap(tester, find.text(option).last);
}

Finder _field(String label) => find.widgetWithText(TextField, label);
final _save = find.widgetWithText(FilledButton, 'Save');

FakeOnboarding _surveyWithCar() =>
    FakeOnboarding()
      ..current = api.SurveyResponse(
        id: 'response',
        definitionId: 'survey-v1',
        surveyKey: 'onboarding',
        version: 1,
        submittedAt: DateTime.utc(2026, 12, 17),
        answers: [
          api.Answer(questionKey: 'car.fuel', choice: 'petrol'),
          api.Answer(questionKey: 'car.consumption_litres', number: 6.5),
          api.Answer(questionKey: 'car.occupancy', number: 2),
        ],
      );

/// The fields that were filled in.
Map<String, Object?> _given(api.TransportEntry entry) => {
  for (final field in entry.toJson().entries)
    if (field.value != null) field.key: field.value,
};

void main() {
  group('rules', () {
    test('distances and fuel use stay in range', () {
      expect(parseDistance('12,5'), 12.5);
      expect(parseDistance('5000'), 5000);
      for (final text in ['', '0', '5001', '1,234', '-3']) {
        expect(parseDistance(text), isNull, reason: text);
      }
      expect(parseConsumption('6,5', api.ConsumptionUnit.lPer100km), 6.5);
      expect(parseConsumption('45', api.ConsumptionUnit.lPer100km), isNull);
      expect(parseConsumption('3', api.ConsumptionUnit.kWhPer100km), isNull);
      expect(parseConsumption('16', api.ConsumptionUnit.kWhPer100km), 16);
    });

    test('the survey car is read without inventing missing answers', () {
      final car = surveyCar(_surveyWithCar().current);
      expect(car, (fuel: 'petrol', consumption: 6.5, occupants: 2));
      expect(surveyCar(null), (fuel: null, consumption: null, occupants: null));
      final electric = surveyCar(
        api.SurveyResponse(
          id: 'r',
          definitionId: 'd',
          surveyKey: 'onboarding',
          version: 1,
          submittedAt: DateTime.utc(2026),
          answers: [
            api.Answer(questionKey: 'car.fuel', choice: 'electric'),
            api.Answer(questionKey: 'car.consumption_litres', number: 6),
            api.Answer(questionKey: 'car.consumption_kwh', unknown: true),
          ],
        ),
      );
      expect(electric.consumption, isNull);
    });
  });

  testWidgets('a bus trip sends only what a bus needs', (tester) async {
    final consumption = FakeConsumption();
    await _openLog(tester, consumption);
    await _tap(tester, find.text('Add trip'));
    await _choose(tester, 'How did you travel?', 'City bus');
    expect(find.text('Fuel'), findsNothing);
    expect(find.textContaining('People'), findsNothing);
    await tester.enterText(_field('Distance (km)'), '12,5');
    await _tap(tester, _save);

    final sent = consumption.creates.single;
    expect(sent.category, api.Category.transport);
    expect(sent.food, isNull);
    expect(_given(sent.transport!), {'distance_km': 12.5, 'mode': 'bus'});
    expect(find.textContaining('12.5 km'), findsOneWidget);
    expect(find.textContaining('Cannot be calculated yet'), findsOneWidget);
  });

  testWidgets('a car trip starts from the survey car and can be changed', (
    tester,
  ) async {
    final consumption = FakeConsumption();
    await _openLog(tester, consumption, onboarding: _surveyWithCar());
    await _tap(tester, find.text('Add trip'));
    await _choose(tester, 'How did you travel?', 'Car');
    expect(
      find.textContaining('Filled in from your habits survey'),
      findsOneWidget,
    );
    expect(find.text('6.5'), findsOneWidget);

    await _choose(tester, 'People in the car, including you', '3');
    await tester.enterText(_field('Distance (km)'), '100');
    await _tap(tester, _save);

    expect(_given(consumption.creates.single.transport!), {
      'consumption': 6.5,
      'distance_km': 100.0,
      'fuel': 'petrol',
      'mode': 'car',
      'occupants': 3,
    });
  });

  testWidgets('an unknown fuel use is sent as unknown, not as zero', (
    tester,
  ) async {
    final consumption = FakeConsumption();
    await _openLog(tester, consumption);
    await _tap(tester, find.text('Add trip'));
    await _choose(tester, 'How did you travel?', 'Car');
    await _tap(tester, _save);
    expect(find.text('Choose the fuel'), findsOneWidget);
    expect(consumption.creates, isEmpty);

    await _choose(tester, 'Fuel', 'Electric');
    expect(find.text('Energy use (kWh per 100 km)'), findsOneWidget);
    await tester.enterText(_field('Energy use (kWh per 100 km)'), '2');
    await tester.enterText(_field('Distance (km)'), '20');
    await _tap(tester, _save);
    expect(find.text('Enter a number from 5 to 60.'), findsOneWidget);

    await _tap(tester, find.text("I don't know the fuel use"));
    await _tap(tester, _save);
    final sent = consumption.creates.single.transport!;
    expect(sent.consumption, isNull);
    expect(sent.occupants, 1);
  });

  testWidgets('walking explains its zero', (tester) async {
    final consumption = FakeConsumption()
      ..result = api.EstimatedResult(
        status: api.ResultStatus.calculated,
        method: api.CalculationMethod.noOperationalEmissions,
        kgCo2e: 0,
        reason: null,
        factor: null,
        methodVersion: 1,
        calculatedAt: DateTime.utc(2026, 12, 21),
      );
    await _openLog(tester, consumption);
    await _tap(tester, find.text('Add trip'));
    await _choose(tester, 'How did you travel?', 'Walking');
    expect(find.textContaining('burn no fuel'), findsOneWidget);
    await tester.enterText(_field('Distance (km)'), '3');
    await _tap(tester, _save);
    expect(find.textContaining('No fuel emissions'), findsOneWidget);
    expect(find.textContaining('CO₂e'), findsNothing);
  });

  testWidgets('a motorcycle trip is corrected with its riders', (tester) async {
    final consumption = FakeConsumption()
      ..add(
        'trip',
        api.TransportEntry(mode: 'motorcycle', distanceKm: 30, occupants: 1),
      );
    await _openLog(tester, consumption);
    expect(find.text('Motorcycle'), findsOneWidget);
    await _tap(tester, find.text('Motorcycle'));
    expect(find.text('Correct trip'), findsOneWidget);
    await _choose(tester, 'People on the motorcycle, including you', '2');
    await _tap(tester, _save);
    final sent = consumption.updates.single;
    expect(sent.expectedRevision, 1);
    expect(sent.transport!.occupants, 2);
    expect(sent.food, isNull);
  });

  testWidgets('fits in Turkish at 2x text', (tester) async {
    final consumption = FakeConsumption();
    await _openLog(
      tester,
      consumption,
      onboarding: _surveyWithCar(),
      language: api.Language.tr,
      textScale: 2,
    );
    await _tap(tester, find.text('Yolculuk ekle'));
    await _choose(tester, 'Nasıl gittin?', 'Araba');
    await tester.scrollUntilVisible(
      find.text('Yakıt tüketimi (L / 100 km)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });
}
