import 'package:carbonlite/core/api/api_gateway.dart';
import 'package:carbonlite/core/api/consumption_repository.dart';
import 'package:carbonlite/core/failure.dart';
import 'package:carbonlite/core/uuid.dart';
import 'package:carbonlite/features/log/log_rules.dart';
import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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

Future<void> _chooseFood(WidgetTester tester, String name) async {
  await _tap(tester, find.text('Food'));
  await _tap(tester, find.text(name));
}

Future<void> _chooseMeal(WidgetTester tester, String meal) async {
  await _tap(tester, find.byType(DropdownButtonFormField<api.Meal>));
  await _tap(tester, find.text(meal).last);
}

final _amountField = find.byType(TextField);
final _save = find.widgetWithText(FilledButton, 'Save');

Future<void> _fillApple(WidgetTester tester, String grams) async {
  await _tap(tester, find.text('Add food').first);
  await _chooseFood(tester, 'Apple');
  await _chooseMeal(tester, 'Lunch');
  await tester.enterText(_amountField, grams);
  await tester.pumpAndSettle();
}

api.FoodEntry _apple({api.Meal meal = api.Meal.lunch, double amount = 200}) =>
    api.FoodEntry(
      foodKey: 'apple',
      meal: meal,
      amount: amount,
      unit: api.FoodUnit.g,
    );

void main() {
  group('rules', () {
    test('amounts accept both separators and stay in range', () {
      expect(parseAmount('12,5', .g), 12.5);
      expect(parseAmount(' 12.50 ', .g), 12.5);
      expect(parseAmount('10000', .g), 10000);
      expect(parseAmount('50', .portion), 50);
      for (final text in ['', '0', '0,00', '-1', '1,234', '1e3', '10001']) {
        expect(parseAmount(text, .g), isNull, reason: text);
      }
      expect(parseAmount('51', .portion), isNull);
    });

    test('search ignores case and Turkish letters', () async {
      final groups = (await FakeConsumption().getFoodCatalog()).groups;
      for (final query in ['istavrit', 'ISTAVRIT', 'İstavrit', 'mackerel']) {
        final found = searchFoods(groups, query);
        expect(found.single.foods.single.key, 'horse_mackerel', reason: query);
      }
      expect(searchFoods(groups, 'BALIK').single.foods, hasLength(2));
      expect(searchFoods(groups, 'pizza'), isEmpty);
      expect(searchFoods(groups, ' '), groups);
    });

    test('UUIDs are valid and differ', () {
      final ids = {for (var i = 0; i < 100; i++) newUuid()};
      expect(ids, hasLength(100));
      final format = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-'
        r'[0-9a-f]{12}$',
      );
      expect(ids.every(format.hasMatch), isTrue);
    });
  });

  test('requests name the calendar day and keep the operation', () async {
    final requests = <http.Request>[];
    final repository = ApiConsumptionRepository(
      ApiGateway(
        baseUrl: 'http://api.test',
        auth: FakeAuth(session: FakeAuth.user),
        httpClient: MockClient((request) async {
          requests.add(request);
          return request.method == 'GET'
              ? http.Response('{"items": []}', 200)
              : http.Response('', 204);
        }),
      ),
    );
    await repository.list(
      DateTime.utc(2026, 12, 21),
      DateTime.utc(2026, 12, 22),
    );
    await repository.delete('entry', operationId: 'op', expectedRevision: 3);

    expect(requests[0].url.queryParameters, {
      'start_date': '2026-12-21T00:00:00.000Z',
      'end_date': '2026-12-22T00:00:00.000Z',
    });
    expect(requests[1].method, 'DELETE');
    expect(requests[1].url.path, '/v1/consumption/entry');
    expect(requests[1].url.queryParameters, {
      'operation_id': 'op',
      'expected_revision': '3',
    });
  });

  group('log', () {
    testWidgets('logs grams and says that nothing is calculated yet', (
      tester,
    ) async {
      final consumption = FakeConsumption();
      await _openLog(tester, consumption);
      expect(find.textContaining('unknown, not zero'), findsOneWidget);

      await _fillApple(tester, '180,5');
      await _tap(tester, _save);

      final sent = consumption.creates.single;
      expect(sent.food!.amount, 180.5);
      expect(sent.food!.unit, api.FoodUnit.g);
      expect(sent.provenance, api.EntryProvenance.userReported);
      expect(sent.timezone, 'Europe/Istanbul');
      expect(sent.toJson()['local_date'], '2026-12-21');
      expect(find.textContaining('180.5 g · Lunch'), findsOneWidget);
      expect(find.textContaining('Cannot be calculated yet'), findsOneWidget);
      expect(find.textContaining('CO₂e'), findsNothing);
    });

    testWidgets('portions are offered only with a sourced size', (
      tester,
    ) async {
      final consumption = FakeConsumption();
      await _openLog(tester, consumption);
      await _tap(tester, find.text('Add food').first);
      await _chooseFood(tester, 'Salmon');
      await _tap(tester, find.text('Portions'));
      expect(find.text('1 portion = 150 g'), findsOneWidget);

      await _chooseFood(tester, 'Horse mackerel');
      expect(find.text('Portions'), findsNothing);
      expect(find.textContaining('no sourced portion'), findsOneWidget);
      expect(find.textContaining('Weigh it raw'), findsOneWidget);

      await _chooseFood(tester, 'Salmon');
      await _tap(tester, find.text('Portions'));
      await _chooseMeal(tester, 'Dinner');
      await tester.enterText(_amountField, '1');
      await _tap(tester, _save);
      final sent = consumption.creates.single;
      expect(sent.food!.unit, api.FoodUnit.portion);
      expect(sent.provenance, api.EntryProvenance.approximate);
    });

    testWidgets('an incomplete form is explained and not sent', (tester) async {
      final consumption = FakeConsumption();
      await _openLog(tester, consumption);
      await _tap(tester, find.text('Add food').first);
      await _tap(tester, _save);
      expect(find.text('Choose a meal'), findsOneWidget);
      expect(find.textContaining('Enter a number above 0'), findsOneWidget);
      expect(consumption.creates, isEmpty);
    });

    testWidgets('an unusual amount is confirmed first', (tester) async {
      final consumption = FakeConsumption();
      await _openLog(tester, consumption);
      await _fillApple(tester, '2000');
      await _tap(tester, _save);
      expect(find.text('Is this amount right?'), findsOneWidget);
      await _tap(tester, find.text('Cancel'));
      expect(consumption.creates, isEmpty);
      await _tap(tester, _save);
      await _tap(tester, find.text('Yes, save'));
      expect(consumption.creates, hasLength(1));
    });

    testWidgets(
      'a lost answer keeps the entry and sending adds nothing twice',
      (tester) async {
        final consumption = FakeConsumption()
          ..failure = AppFailure.network
          ..failAfterSaving = true;
        await _openLog(tester, consumption);
        await _fillApple(tester, '200');
        await _tap(tester, _save);
        // The next successful load sends it again.
        expect(find.text('Food log'), findsOneWidget);
        final [first, second] = consumption.creates;
        expect(second.toJson().toString(), first.toJson().toString());
        expect(consumption.entries, hasLength(1));
        expect(find.text('Apple'), findsOneWidget);
        expect(find.textContaining('waiting to be sent'), findsNothing);
      },
    );

    testWidgets('a refused entry stays in the form; changed content is a new '
        'operation on the same entry', (tester) async {
      final consumption = FakeConsumption()
        ..failure = const AppFailure(FailureKind.validation);
      await _openLog(tester, consumption);
      await _fillApple(tester, '200');
      await _tap(tester, _save);
      expect(find.text('200'), findsOneWidget);
      await tester.enterText(_amountField, '300');
      await _tap(tester, _save);
      final [first, second] = consumption.creates;
      expect(second.id, first.id);
      expect(second.operationId, isNot(first.operationId));
    });

    testWidgets('a double count leads to the existing entry', (tester) async {
      final consumption = FakeConsumption()
        ..add('existing', _apple(meal: api.Meal.wholeDay, amount: 444))
        ..failure = const AppFailure(
          FailureKind.duplicateConsumption,
          details: {'existing_activity_id': 'existing'},
        );
      await _openLog(tester, consumption);
      await _fillApple(tester, '200');
      await _tap(tester, _save);
      // The page returns to the top, where the message is.
      expect(find.textContaining('count it twice'), findsOneWidget);

      await _tap(tester, find.text('Open the existing entry'));
      expect(find.text('Correct entry'), findsOneWidget);
      expect(find.text('444'), findsOneWidget);
      expect(find.text('Whole day (total)'), findsOneWidget);
    });

    testWidgets('corrects an entry and shows a result with its source', (
      tester,
    ) async {
      final consumption = FakeConsumption()
        ..result = api.EstimatedResult(
          status: api.ResultStatus.calculated,
          method: api.CalculationMethod.emissionFactor,
          kgCo2e: 0.1234,
          reason: null,
          factor: api.FactorReference(
            key: 'food.apple',
            version: 1,
            source_: 'Synthetic source',
            geography: 'Nowhere',
            referenceYear: 2000,
            limitations: 'Invented for tests',
          ),
          methodVersion: 1,
          calculatedAt: DateTime.utc(2026, 12, 21),
        )
        ..add('entry', _apple());
      await _openLog(tester, consumption);
      expect(find.textContaining('≈ 0.12 kg CO₂e (estimate)'), findsOneWidget);

      await _tap(tester, find.text('Apple'));
      expect(
        find.text('Source: Synthetic source (Nowhere, 2000)'),
        findsOneWidget,
      );
      await tester.enterText(_amountField, '250');
      await _tap(tester, _save);
      expect(consumption.updates.single.expectedRevision, 1);
      expect(find.textContaining('250 g · Lunch'), findsOneWidget);
    });

    testWidgets('a change made elsewhere is loaded, never overwritten', (
      tester,
    ) async {
      final consumption = FakeConsumption()..add('entry', _apple());
      await _openLog(tester, consumption);
      await _tap(tester, find.text('Apple'));
      consumption.add('entry', _apple(amount: 333), revision: 2);
      await tester.enterText(_amountField, '250');
      await _tap(tester, _save);
      expect(find.textContaining('changed somewhere else'), findsOneWidget);
      expect(find.text('333'), findsOneWidget);
      expect(consumption.entries.single.food!.amount, 333);
    });

    testWidgets('deletes after confirming', (tester) async {
      final consumption = FakeConsumption()..add('entry', _apple());
      await _openLog(tester, consumption);
      await _tap(tester, find.text('Apple'));
      await _tap(tester, find.text('Delete entry'));
      await _tap(tester, find.text('Cancel'));
      expect(consumption.deletes, isEmpty);
      await _tap(tester, find.text('Delete entry'));
      await _tap(tester, find.widgetWithText(FilledButton, 'Delete'));
      expect(consumption.entries, isEmpty);
      expect(find.textContaining('Nothing is logged'), findsOneWidget);
    });

    testWidgets('earlier days reach back one week', (tester) async {
      final consumption = FakeConsumption()
        ..add('entry', _apple(), day: DateTime.utc(2026, 12, 20));
      await _openLog(tester, consumption);
      expect(find.text('Apple'), findsNothing);
      await _tap(tester, find.byTooltip('Previous day'));
      expect(find.text('Apple'), findsOneWidget);
      for (var i = 0; i < 6; i++) {
        await _tap(tester, find.byTooltip('Previous day'));
      }
      final back = tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip('Previous day'),
          matching: find.byType(IconButton),
        ),
      );
      expect(back.onPressed, isNull);

      // A new entry goes to the day on screen.
      await _fillApple(tester, '100');
      await _tap(tester, _save);
      expect(consumption.creates.single.toJson()['local_date'], '2026-12-14');
    });

    testWidgets('a failed load can be tried again', (tester) async {
      final consumption = FakeConsumption()
        ..add('entry', _apple())
        ..listFailure = AppFailure.network;
      await _openLog(tester, consumption);
      expect(find.textContaining('Could not reach the server'), findsOneWidget);
      expect(find.textContaining('Nothing is logged'), findsNothing);
      consumption.listFailure = null;
      await _tap(tester, find.text('Try again'));
      expect(find.text('Apple'), findsOneWidget);
    });

    testWidgets('fits in Turkish at 2x text', (tester) async {
      final consumption = FakeConsumption()..add('entry', _apple());
      await _openLog(
        tester,
        consumption,
        language: api.Language.tr,
        textScale: 2,
      );
      await tester.scrollUntilVisible(
        find.text('Elma'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await _tap(tester, find.text('Elma'));
      expect(find.text('Kaydı düzelt'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
