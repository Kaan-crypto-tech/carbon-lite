import 'dart:convert';

import 'package:carbonlite/core/failure.dart';
import 'package:carbonlite/features/log/entry_template.dart';
import 'package:carbonlite/features/log/pending_queue.dart';
import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fakes.dart';

api.FoodEntry _apple([double amount = 200]) => api.FoodEntry(
  foodKey: 'apple',
  meal: api.Meal.breakfast,
  amount: amount,
  unit: api.FoodUnit.g,
);

final _bus = api.TransportEntry(
  mode: 'bus',
  distanceKm: 4,
  fuel: null,
  consumption: null,
  occupants: null,
  flight: null,
  insteadOf: null,
);

/// One phone and one server. The app on it can be closed and opened again.
class _World {
  _World(this.tester);

  final WidgetTester tester;
  final auth = FakeAuth(session: FakeAuth.user);
  final account = FakeAccount();
  final onboarding = FakeOnboarding();
  final consumption = FakeConsumption();
  final routines = FakeRoutines();
  final store = FakeSecureStore();
  DateTime now = DateTime(2026, 12, 21, 12);

  set offline(bool value) {
    account.offline = value;
    onboarding.offline = value;
    consumption.offline = value;
    routines.offline = value;
  }

  Future<void> open({
    api.Language language = api.Language.en,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    account.profile = api.ProfileResponse(
      ageBand: api.AgeBand.n18plus,
      city: null,
      countryCode: 'TR',
      language: language,
      revision: 1,
      timezone: 'Europe/Istanbul',
      updatedAt: DateTime.utc(2026, 12, 16),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      testApp(
        await testOverrides(
          auth: auth,
          account: account,
          onboarding: onboarding,
          consumption: consumption,
          routines: routines,
          store: store,
          clock: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openLog() async {
    await open();
    await tap(find.byIcon(Icons.edit_note_outlined));
  }

  Future<void> tap(Finder finder) async {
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

  /// Logs an apple through the form.
  Future<void> logApple(String grams) async {
    await tap(find.text('Add food').first);
    await tap(find.text('Food'));
    await tap(find.text('Apple'));
    await tap(find.byType(DropdownButtonFormField<api.Meal>));
    await tap(find.text('Lunch').last);
    await tester.enterText(find.byType(TextField), grams);
    await tap(_save);
  }

  Future<void> resume() async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }
}

final _save = find.widgetWithText(FilledButton, 'Save');
final _waiting = find.textContaining('waiting to be sent and not counted');

void main() {
  group('viewing', () {
    testWidgets('a restart without a connection shows the last answers', (
      tester,
    ) async {
      final world = _World(tester);
      world.consumption
        ..add('today', _apple())
        ..add('old', _bus, day: DateTime.utc(2026, 12, 15));
      world.routines.add('r', 'My breakfast', food: _apple());
      await world.openLog();
      expect(find.textContaining('No connection'), findsNothing);

      world
        ..offline = true
        ..now = DateTime(2026, 12, 21, 18);
      await world.openLog();
      expect(find.text('Apple'), findsOneWidget);
      // The time of the loading, not of the restart.
      expect(find.text('No connection. Last updated: 12:00'), findsOneWidget);
      for (var day = 0; day < 6; day++) {
        await world.tap(find.byTooltip('Previous day'));
      }
      expect(find.text('City bus'), findsOneWidget);
      await world.tap(find.byIcon(Icons.home_outlined));
      expect(find.textContaining('Could not reach'), findsNothing);
      expect(find.text('No connection. Last updated: 12:00'), findsOneWidget);
    });

    testWidgets('a day the phone knows nothing about is not empty', (
      tester,
    ) async {
      final world = _World(tester);
      await world.openLog();
      world
        ..offline = true
        ..now = DateTime(2026, 12, 22, 9);
      await world.openLog();
      expect(find.textContaining('cannot be shown'), findsOneWidget);
      await world.tap(find.byIcon(Icons.home_outlined));
      expect(find.textContaining('is not on the phone'), findsOneWidget);
      await world.tap(find.byTooltip('Previous day'));
      expect(find.textContaining('is not on the phone'), findsNothing);
    });

    testWidgets('history keeps its first page, for every filter', (
      tester,
    ) async {
      final world = _World(tester);
      world.consumption
        ..pageSize = 3
        ..add('bus', _bus);
      for (var i = 1; i < 5; i++) {
        world.consumption.add(
          '$i',
          _apple(),
          day: DateTime.utc(2026, 12, 21 - i),
        );
      }
      await world.openLog();
      await world.tap(find.text('History'));
      world.offline = true;
      await world.openLog();
      await world.tap(find.text('History'));
      expect(find.text('Apple'), findsNWidgets(2));
      expect(find.text('City bus'), findsOneWidget);
      expect(find.text('Older entries need a connection.'), findsOneWidget);
      await world.tap(find.widgetWithText(ChoiceChip, 'Transport'));
      expect(find.text('Apple'), findsNothing);
      expect(find.text('City bus'), findsOneWidget);
    });

    testWidgets('a slow server does not hold back what the phone has', (
      tester,
    ) async {
      final world = _World(tester);
      world.consumption.add('today', _apple());
      await world.openLog();
      world.consumption.listDelay = const Duration(seconds: 14);
      await world.open();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await world.tap(find.byIcon(Icons.edit_note_outlined));
      expect(find.text('Apple'), findsOneWidget);
      expect(find.textContaining('No connection'), findsOneWidget);
      await tester.pump(const Duration(seconds: 15));
    });

    testWidgets('another account never sees the copies', (tester) async {
      final world = _World(tester);
      world.consumption.add('today', _apple());
      await world.openLog();
      world.store.values.updateAll(
        (_, value) => value.replaceAll('"user-1"', '"user-2"'),
      );
      world.offline = true;
      await world.open();
      expect(find.text('Apple'), findsNothing);
      expect(find.textContaining('No connection. Last'), findsNothing);
    });

    testWidgets('a damaged copy is ignored', (tester) async {
      final world = _World(tester);
      await world.openLog();
      world.store.values.updateAll((_, _) => '{');
      world.store.values.remove('carbonlite.pending');
      await world.openLog();
      expect(find.text('Food log'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('logging', () {
    testWidgets('an entry waits through a restart and is sent once', (
      tester,
    ) async {
      final world = _World(tester);
      await world.openLog();
      world.offline = true;
      await world.logApple('200');
      expect(find.textContaining('Saved on this phone'), findsOneWidget);
      expect(_waiting, findsOneWidget);
      expect(find.text('Waiting to be sent, not counted yet'), findsOneWidget);
      expect(world.consumption.entries, isEmpty);

      await world.openLog();
      expect(_waiting, findsOneWidget);
      // Home says that the total lacks it.
      await world.tap(find.byIcon(Icons.home_outlined));
      expect(_waiting, findsOneWidget);

      world.offline = false;
      await world.openLog();
      expect(world.consumption.entries, hasLength(1));
      expect(_waiting, findsNothing);
      expect(find.text('Apple'), findsOneWidget);
      expect({
        for (final request in world.consumption.creates) request.id,
      }, hasLength(1));
      expect(world.store.values, isNot(contains('carbonlite.pending')));
    });

    testWidgets('coming back to the app sends', (tester) async {
      final world = _World(tester);
      await world.openLog();
      world.offline = true;
      await world.logApple('200');
      world.offline = false;
      await world.resume();
      expect(world.consumption.entries, hasLength(1));
      expect(_waiting, findsNothing);
    });

    testWidgets('an open app tries again by itself', (tester) async {
      final world = _World(tester);
      await world.openLog();
      world.offline = true;
      await world.logApple('200');
      world.offline = false;
      await tester.pump(const Duration(minutes: 2));
      await tester.pumpAndSettle();
      expect(world.consumption.entries, hasLength(1));
      expect(_waiting, findsNothing);
    });

    testWidgets('a waiting entry can be corrected and deleted offline', (
      tester,
    ) async {
      final world = _World(tester);
      await world.openLog();
      world.offline = true;
      await world.logApple('200');
      await world.tap(find.textContaining('Apple · 200 g'));
      await tester.enterText(find.byType(TextField), '150');
      await world.tap(_save);
      expect(find.textContaining('Apple · 150 g'), findsOneWidget);
      expect(find.textContaining('Apple · 200 g'), findsNothing);

      await world.tap(find.textContaining('Apple · 150 g'));
      await world.tap(find.text('Delete entry'));
      await world.tap(find.widgetWithText(FilledButton, 'Delete'));
      expect(_waiting, findsNothing);
      world.offline = false;
      await world.openLog();
      expect(world.consumption.entries, isEmpty);
    });

    testWidgets('a refused entry stays with its reason until corrected', (
      tester,
    ) async {
      final world = _World(tester);
      await world.openLog();
      world.offline = true;
      await world.logApple('200');
      world
        ..offline = false
        ..consumption.failure = const AppFailure(FailureKind.editWindowClosed);
      await world.openLog();
      expect(find.textContaining('1 entry was not accepted'), findsOneWidget);
      expect(find.textContaining('Not accepted. '), findsOneWidget);
      final sent = world.consumption.creates.length;
      // It is not sent again by itself.
      await world.openLog();
      expect(world.consumption.creates, hasLength(sent));

      await world.tap(find.textContaining('not accepted. Tap'));
      expect(find.text('Send now'), findsNothing);
      await world.tap(find.textContaining('Apple · 200 g'));
      await world.tap(_save);
      expect(find.text('Everything has been sent.'), findsOneWidget);
      expect(world.consumption.entries, hasLength(1));
    });

    testWidgets('a refused entry does not hold back the next one', (
      tester,
    ) async {
      final world = _World(tester);
      await world.openLog();
      world.offline = true;
      await world.logApple('200');
      await world.logApple('100');
      world
        ..offline = false
        ..consumption.failure = const AppFailure(FailureKind.validation);
      await world.openLog();
      expect(world.consumption.entries.single.food!.amount, 100);
      expect(find.textContaining('1 entry was not accepted'), findsOneWidget);
    });

    testWidgets('an answered routine is not suggested again', (tester) async {
      final world = _World(tester);
      world.routines.add('r', 'My breakfast', food: _apple(), weekdays: [1]);
      await world.openLog();
      world.offline = true;
      await world.tap(_save);
      expect(find.text('Usual for this day'), findsNothing);
      expect(_waiting, findsOneWidget);
      world.offline = false;
      await world.openLog();
      expect(world.consumption.creates.last.routineId, 'r');
      expect(world.consumption.entries, hasLength(1));
    });

    testWidgets('warns before the days to add it run out', (tester) async {
      final world = _World(tester);
      await world.openLog();
      world.offline = true;
      await world.logApple('200');
      world.now = DateTime(2026, 12, 25, 9);
      await world.openLog();
      await world.tap(_waiting);
      expect(find.textContaining('Connect by'), findsOneWidget);
    });

    testWidgets('if the phone cannot store it, the form keeps it', (
      tester,
    ) async {
      final world = _World(tester);
      await world.openLog();
      world
        ..offline = true
        ..store.failing = true;
      await world.logApple('200');
      expect(find.textContaining('Could not reach the server'), findsOneWidget);
      expect(find.text('200'), findsOneWidget);
    });

    testWidgets('a stored entry cannot be changed offline', (tester) async {
      final world = _World(tester);
      world.consumption.add('today', _apple());
      await world.openLog();
      world.offline = true;
      await world.tap(find.text('Apple'));
      await world.tap(_save);
      expect(find.textContaining('Could not reach the server'), findsOneWidget);
      expect(world.store.values, isNot(contains('carbonlite.pending')));
    });

    testWidgets('signing out warns, then removes everything', (tester) async {
      final world = _World(tester);
      await world.openLog();
      world.offline = true;
      await world.logApple('200');
      // The message at the bottom covers the button for a moment.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await world.tap(find.byIcon(Icons.person_outline));
      await world.tap(find.text('Sign out'));
      expect(find.textContaining('1 entry has not been sent'), findsOneWidget);
      await world.tap(find.text('Cancel'));
      expect(world.store.values, contains('carbonlite.pending'));
      await world.tap(find.text('Sign out'));
      await world.tap(find.widgetWithText(FilledButton, 'Sign out'));
      expect(world.store.values, isEmpty);
    });

    testWidgets('fits in Turkish at 2x text', (tester) async {
      final world = _World(tester);
      await world.openLog();
      world.offline = true;
      await world.logApple('200');
      // The language comes from the profile kept on the phone.
      world.store.values.updateAll(
        (_, value) => value.replaceAll('"language":"en"', '"language":"tr"'),
      );
      await world.open(textScale: 2);
      expect(find.textContaining('Bağlantı yok.'), findsOneWidget);
      await world.tap(find.textContaining('gönderilmeyi bekliyor'));
      expect(find.text('Gönderilmeyi bekleyenler'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Şimdi gönder'), 100);
      expect(tester.takeException(), isNull);
    });
  });

  test('a waiting trip survives storage unchanged', () {
    final entry = PendingEntry(
      id: 'id',
      operationId: 'operation',
      day: DateTime.utc(2026, 12, 21),
      timezone: 'Europe/Istanbul',
      template: EntryTemplate(
        provenance: api.EntryProvenance.approximate,
        transport: api.RoutineTransport(
          mode: 'plane',
          distanceKm: null,
          fuel: null,
          consumption: null,
          occupants: null,
          flight: api.FlightResponse(
            origin: FakeConsumption.airports[0],
            destination: FakeConsumption.airports[1],
            cabin: 'economy',
          ),
          insteadOf: api.AlternativeResponse(
            mode: 'bus',
            fuel: null,
            consumption: null,
          ),
        ),
        routineId: 'routine',
      ),
      rejection: FailureKind.validation,
    );
    final copy = PendingEntry.fromJson(jsonDecode(jsonEncode(entry)))!;
    expect(jsonEncode(copy.request), jsonEncode(entry.request));
    expect(copy.day, entry.day);
    expect(copy.rejection, entry.rejection);
  });
}
