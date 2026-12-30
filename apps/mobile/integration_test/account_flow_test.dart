import 'dart:convert';
import 'dart:io';

import 'package:carbonlite/l10n/app_localizations.dart';
import 'package:carbonlite/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

/// Runs on a phone against the real local API, Auth and test mailbox, with a
/// new synthetic account that the test deletes at the end.
/// Start it with: scripts/run_mobile_dev.sh --test
const _mailbox = 'http://127.0.0.1:54324/api/v1';

/// Refuses every new connection while [down], as a phone without internet.
class _Connection extends HttpOverrides {
  bool down = false;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)
        // Every request needs a new connection, which can then be refused.
        ..idleTimeout = Duration.zero
        ..connectionFactory = (uri, proxyHost, proxyPort) => down
            ? throw const SocketException('synthetic: no connection')
            : Socket.startConnect(uri.host, uri.port);
}

/// Waits for a widget. pumpAndSettle cannot be used while progress is shown.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  final end = DateTime.now().add(const Duration(seconds: 30));
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) fail('Timed out waiting for $finder');
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _waitGone(WidgetTester tester, Finder finder) async {
  final end = DateTime.now().add(const Duration(seconds: 30));
  while (finder.evaluate().isNotEmpty) {
    if (DateTime.now().isAfter(end)) fail('Still there: $finder');
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _waitFor(tester, finder);
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> _scrollAndTap(
  WidgetTester tester,
  Finder finder,
  Finder list,
) async {
  await tester.scrollUntilVisible(finder, 300, scrollable: list);
  await _tap(tester, finder);
}

/// One survey screen: tap or type the answer, then go on.
Future<void> _answer(
  WidgetTester tester, {
  String? choose,
  String? type,
  String button = 'Next',
}) async {
  final list = find.byType(Scrollable).first;
  if (choose != null) await _scrollAndTap(tester, find.text(choose), list);
  if (type != null) {
    await tester.scrollUntilVisible(
      find.byType(TextField),
      200,
      scrollable: list,
    );
    await tester.enterText(find.byType(TextField), type);
    await tester.pump();
  }
  await _tap(tester, find.widgetWithText(FilledButton, button));
}

AppLocalizations _text(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first));

Future<String> _confirmationCode(String email) async {
  final end = DateTime.now().add(const Duration(seconds: 20));
  while (DateTime.now().isBefore(end)) {
    final search = await http.get(
      Uri.parse('$_mailbox/search')
          .replace(queryParameters: {'query': 'to:$email'}),
    );
    final messages =
        (jsonDecode(search.body) as Map<String, dynamic>)['messages'] as List;
    if (messages.isNotEmpty) {
      final id = (messages.first as Map<String, dynamic>)['ID'];
      final message = await http.get(Uri.parse('$_mailbox/message/$id'));
      final html =
          (jsonDecode(message.body) as Map<String, dynamic>)['HTML'] as String;
      return RegExp(r'\b\d{6}\b').firstMatch(html)!.group(0)!;
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
  fail('No confirmation email arrived');
}

/// From the Log tab: add an apple in grams. On a small screen the keyboard
/// hides part of the form, so every control is scrolled to first.
Future<void> _logApple(
  WidgetTester tester, {
  required String meal,
  required String grams,
}) async {
  await _tap(tester, find.text('Add food'));
  await _tap(tester, find.text('Food'));
  await _waitFor(tester, find.byType(TextField));
  await tester.enterText(find.byType(TextField), 'elma');
  await tester.pump();
  await _tap(tester, find.text('Apple'));
  await _fillEntry(tester, meal: meal, grams: grams);
}

Future<void> _fillEntry(
  WidgetTester tester, {
  String? meal,
  required String grams,
}) async {
  final form = find.byType(Scrollable).first;
  if (meal != null) {
    await _scrollAndTap(
      tester,
      find.byWidgetPredicate((w) => w is DropdownButtonFormField),
      form,
    );
    await _tap(tester, find.text(meal).last);
  }
  await tester.scrollUntilVisible(
    find.byType(TextField),
    200,
    scrollable: form,
  );
  await tester.enterText(find.byType(TextField), grams);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump(const Duration(milliseconds: 500));
  await _scrollAndTap(tester, find.widgetWithText(FilledButton, 'Save'), form);
}

Future<void> _chooseMode(WidgetTester tester, String mode) async {
  await _tap(
    tester,
    find.ancestor(
      of: find.text('How did you travel?'),
      matching: find.byWidgetPredicate((w) => w is DropdownButtonFormField),
    ),
  );
  await _tap(tester, find.text(mode).last);
}

Future<void> _chooseAirport(
  WidgetTester tester,
  String label,
  String query,
  String airport,
) async {
  await _tap(tester, find.widgetWithText(ListTile, label));
  await _waitFor(tester, find.byType(TextField));
  await tester.enterText(find.byType(TextField), query);
  await _tap(tester, find.text(airport));
}

/// From the Log tab: add a trip without a car.
Future<void> _logTrip(
  WidgetTester tester, {
  required String mode,
  required String km,
}) async {
  final form = find.byType(Scrollable).first;
  await _tap(tester, find.text('Add trip'));
  await _chooseMode(tester, mode);
  final distance = find.widgetWithText(TextField, 'Distance (km)');
  await tester.scrollUntilVisible(distance, 200, scrollable: form);
  await tester.enterText(distance, km);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump(const Duration(milliseconds: 500));
  await _scrollAndTap(tester, find.widgetWithText(FilledButton, 'Save'), form);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'sign up, set up, survey, sign out, sign in, log food, trips and a flight, use a routine, home total, history, offline, delete',
    (tester) async {
      final email =
          'synthetic-${DateTime.now().millisecondsSinceEpoch}@example.test';
      const password = 'synthetic-only-1';
      final mainList = find.byType(Scrollable).first;

      final connection = _Connection();
      HttpOverrides.global = connection;
      addTearDown(() => HttpOverrides.global = null);
      await app.main();
      await _waitFor(tester, find.byType(Scaffold));
      await _waitFor(tester, find.byType(FilledButton));

      await _tap(tester, find.text(_text(tester).createAccount));
      await _tap(tester, find.text(_text(tester).ageBand18Plus));
      await _tap(tester, find.text(_text(tester).continueAction));
      await _waitFor(tester, find.byType(TextFormField));
      await tester.enterText(find.byType(TextFormField).at(0), email);
      await tester.enterText(find.byType(TextFormField).at(1), password);
      await _tap(tester, find.byType(FilledButton));

      await _waitFor(tester, find.text(_text(tester).verifyTitle));
      final code = await _confirmationCode(email);
      await tester.enterText(find.byType(TextField), code);
      await tester.pump();
      await _tap(tester, find.byType(FilledButton));

      await _waitFor(tester, find.text(_text(tester).fieldCountryHint));
      await _tap(tester, find.text('English'));
      await _tap(tester, find.text(_text(tester).fieldCountryHint));
      final turkey = find.textContaining(RegExp(r'^T[uü]rk(ey|iye)$'));
      await _scrollAndTap(tester, turkey, find.byType(Scrollable).last);
      await _scrollAndTap(
        tester,
        find.widgetWithText(FilledButton, _text(tester).save),
        mainList,
      );

      // The survey is required before the app opens (REQ-CORE-001). The saved
      // language (English) already applies.
      await _waitFor(tester, find.text('Which of these do you usually eat?'));
      await _answer(tester, choose: 'Chicken');
      await _answer(tester, type: '3');
      await _answer(tester, choose: 'A medium amount');
      await _answer(tester, choose: 'Car');
      await _answer(tester, type: '10');
      await _answer(tester, type: '12,5');
      await _answer(tester, choose: 'Petrol');
      await _answer(tester, type: '6,5');
      await _answer(tester, type: '1');
      await _answer(tester, type: '0');
      await _answer(tester, choose: "I don't know", button: 'Submit');

      await _waitFor(tester, find.text('Your footprint overview'));
      await _tap(tester, find.text('Profile'));
      // Checked first: reaching the theme buttons may scroll the address away.
      await _waitFor(tester, find.text(email));
      await _tap(tester, find.text('Dark'));
      await _waitFor(
        tester,
        find.byWidgetPredicate(
          (w) => w is MaterialApp && w.themeMode == ThemeMode.dark,
        ),
      );
      await _scrollAndTap(tester, find.text('Sign out'), mainList);

      await _waitFor(tester, find.byType(OutlinedButton));
      await _tap(tester, find.byType(OutlinedButton));
      await _waitFor(tester, find.byType(TextFormField));
      await tester.enterText(find.byType(TextFormField).at(0), email);
      await tester.enterText(find.byType(TextFormField).at(1), password);
      await _tap(tester, find.byType(FilledButton));

      // The profile, theme and submitted survey come back from the server, so
      // the survey is not asked again.
      await _waitFor(tester, find.text('Your footprint overview'));
      final restored = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(restored.themeMode, ThemeMode.dark);

      // Food logging (P1-02): no factor is approved, so the result is unknown.
      await _tap(tester, find.text('Log'));
      await _waitFor(tester, find.textContaining('unknown, not zero'));
      await _logApple(tester, meal: 'Lunch', grams: '180,5');
      await _waitFor(tester, find.textContaining('180.5 g · Lunch'));
      expect(find.textContaining('Cannot be calculated yet'), findsWidgets);
      expect(find.textContaining('CO₂e'), findsNothing);

      // A whole-day total of the same food would count it twice.
      await _logApple(tester, meal: 'Whole day (total)', grams: '100');
      await _waitFor(tester, find.textContaining('count it twice'));
      await _tap(tester, find.text('Open the existing entry'));
      await _waitFor(tester, find.text('Correct entry'));
      await _fillEntry(tester, grams: '250');
      await _waitFor(tester, find.textContaining('250 g · Lunch'));
      expect(find.textContaining('180.5 g'), findsNothing);

      // Trips (P1-03): a bus has no approved factor yet; walking is zero by
      // the boundary, and the app says so instead of showing a number.
      await _logTrip(tester, mode: 'City bus', km: '12');
      await _waitFor(tester, find.textContaining('12 km'));
      await _logTrip(tester, mode: 'Walking', km: '2,5');
      await _waitFor(tester, find.textContaining('No fuel emissions'));

      // A flight (P1-03b): the server knows the airports and the distance.
      await _tap(tester, find.text('Add trip'));
      await _chooseMode(tester, 'Plane');
      await _chooseAirport(tester, 'From', 'istanbul', 'Istanbul (IST)');
      await _chooseAirport(tester, 'To', 'esb', 'Ankara (ESB)');
      final form = find.byType(Scrollable).first;
      await _scrollAndTap(tester, find.text('Cabin class'), form);
      await _tap(tester, find.text('Economy').last);
      await _scrollAndTap(
        tester,
        find.widgetWithText(FilledButton, 'Save'),
        form,
      );
      await _waitFor(tester, find.textContaining('IST → ESB · 381.3 km'));

      // Routines: save the bus trip for every day. The trip logged before
      // is no answer to it, so it is suggested once and then confirmed.
      await _tap(tester, find.widgetWithText(ListTile, 'City bus'));
      final entryForm = find.byType(Scrollable).first;
      await _scrollAndTap(tester, find.text('Add to favourites'), entryForm);
      await _waitFor(tester, find.text('New favourite'));
      await tester.enterText(find.byType(TextField), 'Way to school');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(const Duration(milliseconds: 500));
      for (var day = 0; day < 7; day++) {
        await _tap(tester, find.byType(FilterChip).at(day));
      }
      await _scrollAndTap(
        tester,
        find.widgetWithText(FilledButton, 'Save'),
        find.byType(Scrollable).first,
      );
      await _waitFor(tester, find.text('Correct trip'));
      await _tap(tester, find.byType(BackButton));
      await _waitFor(tester, find.text('Usual for this day'));
      expect(find.text('Way to school'), findsOneWidget);
      await _tap(tester, find.widgetWithText(FilledButton, 'Save'));
      await _waitGone(tester, find.text('Usual for this day'));

      // Home (P1-04): walking is a known zero, the apple, both bus trips
      // and the flight have no result yet, so the total is partial and says so.
      await _tap(tester, find.text('Home'));
      await _waitFor(tester, find.text('Partial total'));
      await _waitFor(
        tester,
        find.textContaining('4 of 5 entries could not be calculated'),
      );

      // History (P1-05): all five entries; deleting the walk there leaves
      // Home without any known result.
      await _tap(tester, find.text('Log'));
      // The list may still be scrolled down to its last entries.
      await tester.scrollUntilVisible(
        find.text('History'),
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await _tap(tester, find.text('History'));
      await _waitFor(tester, find.textContaining('everything you logged'));
      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('City bus'), findsNWidgets(2));
      await _tap(tester, find.widgetWithText(ChoiceChip, 'Food'));
      await _waitFor(tester, find.textContaining('everything you logged'));
      expect(find.text('City bus'), findsNothing);
      await _tap(tester, find.widgetWithText(ChoiceChip, 'All'));
      await _tap(tester, find.widgetWithText(ListTile, 'Walking'));
      await _scrollAndTap(
        tester,
        find.text('Delete entry'),
        find.byType(Scrollable).first,
      );
      await _tap(tester, find.widgetWithText(FilledButton, 'Delete'));
      await _waitFor(tester, find.textContaining('everything you logged'));
      expect(find.text('Walking'), findsNothing);
      await _tap(tester, find.byType(BackButton));
      await _tap(tester, find.text('Home'));
      await _waitFor(tester, find.text('No total yet'));

      // Offline: an entry is kept on the phone and survives a new start of
      // the app, which reads the session and the last answers from there.
      connection.down = true;
      await _tap(tester, find.text('Log'));
      await _logApple(tester, meal: 'Dinner', grams: '90');
      await _waitFor(tester, find.textContaining('Apple · 90 g · Dinner'));
      await tester.pumpWidget(const SizedBox());
      await Supabase.instance.dispose();
      await app.main();
      await _waitFor(tester, find.text('Your footprint overview'));
      await _waitFor(tester, find.textContaining('No connection'));
      await _waitFor(tester, find.textContaining('1 entry is waiting'));
      await _tap(tester, find.text('Log'));
      await _waitFor(tester, find.textContaining('Apple · 90 g · Dinner'));

      connection.down = false;
      await _tap(tester, find.textContaining('1 entry is waiting'));
      await _tap(tester, find.text('Send now'));
      await _waitFor(tester, find.text('Everything has been sent.'));
      await _tap(tester, find.byType(BackButton));
      await _waitGone(tester, find.textContaining('No connection'));
      await tester.scrollUntilVisible(
        find.textContaining('90 g · Dinner'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      await _tap(tester, find.text('Profile'));
      await _waitFor(tester, find.text(email));
      await _scrollAndTap(tester, find.text('Delete account'), mainList);
      await _tap(tester, find.text('Delete everything'));
      await _waitFor(tester, find.text(_text(tester).createAccount));
    },
  );
}
