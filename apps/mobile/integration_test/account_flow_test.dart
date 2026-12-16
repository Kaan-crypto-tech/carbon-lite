import 'dart:convert';

import 'package:carbonlite/l10n/app_localizations.dart';
import 'package:carbonlite/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Runs on a phone against the real local API, Auth and test mailbox, with a
/// new synthetic account that the test deletes at the end.
/// Start it with: scripts/run_mobile_dev.sh --test
const _mailbox = 'http://127.0.0.1:54324/api/v1';

/// Waits for a widget. pumpAndSettle cannot be used while progress is shown.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  final end = DateTime.now().add(const Duration(seconds: 30));
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) fail('Timed out waiting for $finder');
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump(const Duration(milliseconds: 500));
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

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign up, set up, sign out, sign in and delete', (tester) async {
    final email =
        'synthetic-${DateTime.now().millisecondsSinceEpoch}@example.test';
    const password = 'synthetic-only-1';
    final mainList = find.byType(Scrollable).first;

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

    // The saved language (English) now applies to the whole app.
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

    // The profile and theme come back from the server.
    await _waitFor(tester, find.text('Your footprint overview'));
    final restored = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(restored.themeMode, ThemeMode.dark);

    await _tap(tester, find.text('Profile'));
    await _waitFor(tester, find.text(email));
    await _scrollAndTap(tester, find.text('Delete account'), mainList);
    await _tap(tester, find.text('Delete everything'));
    await _waitFor(tester, find.text(_text(tester).createAccount));
  });
}
