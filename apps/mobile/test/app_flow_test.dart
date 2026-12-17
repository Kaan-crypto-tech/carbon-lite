import 'package:carbonlite/core/failure.dart';
import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fakes.dart';

void _phone(WidgetTester tester, {double textScale = 1}) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

FakeAccount _completeAccount({api.Theme theme = api.Theme.system}) =>
    FakeAccount()
      ..profile = api.ProfileResponse(
        ageBand: api.AgeBand.n18plus,
        city: null,
        countryCode: 'TR',
        language: api.Language.en,
        revision: 1,
        timezone: 'Europe/Istanbul',
        updatedAt: DateTime.utc(2026, 12, 16),
      )
      ..preferences = api.PreferencesResponse(
        reminderEnabled: true,
        reminderTime: null,
        reminderWeekday: null,
        revision: 1,
        theme: theme,
        updatedAt: DateTime.utc(2026, 12, 16),
      );

Future<void> _pump(
  WidgetTester tester, {
  required FakeAuth auth,
  required FakeAccount account,
  Map<String, Object> prefs = const {},
}) async {
  await tester.pumpWidget(
    testApp(
      await testOverrides(
        auth: auth,
        account: account,
        initialPreferences: prefs,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Picks Turkey in the country sheet. The sheet is the topmost scrollable.
Future<void> _pickTurkey(WidgetTester tester) async {
  final turkey = find.text('Turkey');
  await tester.scrollUntilVisible(
    turkey,
    300,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(turkey);
  await tester.pumpAndSettle();
}

/// Scrolls a lazily built list until the target exists, then taps it.
Future<void> _tapAfterScroll(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  // Visible can mean a sliver at the edge; bring it fully into view.
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  group('signed out', () {
    testWidgets('starts on the welcome screen', (tester) async {
      _phone(tester);
      await _pump(tester, auth: FakeAuth(), account: FakeAccount());
      expect(find.text('Create account'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
    });

    testWidgets('age gate blocks under 13 and stores nothing', (tester) async {
      _phone(tester);
      final auth = FakeAuth();
      await _pump(tester, auth: auth, account: FakeAccount());
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Under 13'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Nothing has been saved'), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Continue'),
      );
      expect(button.onPressed, isNull);
      expect(auth.calls, isEmpty);
    });

    testWidgets('sign-up leads to the code screen and a good code signs in', (
      tester,
    ) async {
      _phone(tester);
      final semantics = tester.ensureSemantics();
      final auth = FakeAuth();
      await _pump(tester, auth: auth, account: FakeAccount());
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('18 or older'));
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'synthetic@example.test',
      );
      await tester.pump();
      await tester.enterText(find.byType(TextFormField).at(1), 'longenough1');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
      await tester.pumpAndSettle();
      expect(auth.calls, ['signUp:synthetic@example.test']);
      expect(find.text('Check your email'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '000000');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Confirm'));
      await tester.pumpAndSettle();
      expect(find.textContaining('wrong or has expired'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '123456');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Confirm'));
      await tester.pumpAndSettle();
      // Signed in with an empty profile: first-time setup, age band prefilled.
      expect(find.text('About you'), findsOneWidget);
      // The age band chosen before sign-up is carried into the form.
      final adult = find.ancestor(
        of: find.text('18 or older'),
        matching: find.byType(ListTile),
      );
      expect(tester.getSemantics(adult), isSemantics(isChecked: true));
      semantics.dispose();
    });

    testWidgets('sign-up rejects a short password before calling the server', (
      tester,
    ) async {
      _phone(tester);
      final auth = FakeAuth();
      await _pump(tester, auth: auth, account: FakeAccount());
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('13–17'));
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'synthetic@example.test',
      );
      await tester.pump();
      await tester.enterText(find.byType(TextFormField).at(1), 'short');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
      await tester.pumpAndSettle();
      expect(auth.calls, isEmpty);
      expect(find.textContaining('at least 8 characters'), findsWidgets);
    });

    testWidgets('a wrong password shows a localized error, not server text', (
      tester,
    ) async {
      _phone(tester);
      final auth = FakeAuth()
        ..signInFailure = const AppFailure(
          FailureKind.invalidCredentials,
          code: 'INVALID_CREDENTIALS',
        );
      await _pump(tester, auth: auth, account: FakeAccount());
      await tester.tap(find.widgetWithText(OutlinedButton, 'Sign in'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'synthetic@example.test',
      );
      await tester.pump();
      await tester.enterText(find.byType(TextFormField).at(1), 'wrongpass');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(
        find.text('The email or password is not correct.'),
        findsOneWidget,
      );
    });
  });

  group('first-time setup', () {
    testWidgets('save stays disabled until every required field is set', (
      tester,
    ) async {
      _phone(tester);
      final auth = FakeAuth(session: FakeAuth.user);
      final account = FakeAccount();
      await _pump(tester, auth: auth, account: account);
      expect(find.text('About you'), findsOneWidget);
      final save = find.widgetWithText(FilledButton, 'Save');
      await tester.scrollUntilVisible(
        save,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
    });

    testWidgets('a complete form saves once and opens the app', (tester) async {
      _phone(tester);
      final auth = FakeAuth(session: FakeAuth.user);
      final account = FakeAccount();
      await _pump(tester, auth: auth, account: account);

      await tester.tap(find.text('English'));
      await tester.pump();
      await tester.tap(find.text('Choose your country'));
      await tester.pumpAndSettle();
      await _pickTurkey(tester);
      await _tapAfterScroll(tester, find.text('18 or older'));
      await _tapAfterScroll(tester, find.widgetWithText(FilledButton, 'Save'));

      expect(account.saved, hasLength(1));
      expect(account.saved.single, {
        'expected_revision': 0,
        'language': 'en',
        'country_code': 'TR',
        'city': null,
        'timezone': 'Europe/Istanbul',
        'age_band': '18_plus',
      });
      expect(find.text('Your footprint overview'), findsOneWidget);
    });

    testWidgets('choosing under 13 deletes the new account after confirming', (
      tester,
    ) async {
      _phone(tester);
      final auth = FakeAuth(session: FakeAuth.user);
      final account = FakeAccount();
      await _pump(tester, auth: auth, account: account);
      await tester.tap(find.text('English'));
      await tester.pump();
      await tester.tap(find.text('Choose your country'));
      await tester.pumpAndSettle();
      await _pickTurkey(tester);
      await _tapAfterScroll(tester, find.text('Under 13'));
      await _tapAfterScroll(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text('Delete account'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete account'));
      await tester.pumpAndSettle();
      expect(account.deleted, isTrue);
      expect(account.saved, isEmpty);
      expect(auth.currentSession, isNull);
      expect(find.text('Create account'), findsOneWidget);
    });
  });

  group('main shell', () {
    testWidgets('has five tabs and honest placeholders', (tester) async {
      _phone(tester);
      await _pump(
        tester,
        auth: FakeAuth(session: FakeAuth.user),
        account: _completeAccount(),
      );
      for (final label in ['Home', 'Log', 'Analytics', 'Tips', 'Profile']) {
        expect(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(label),
          ),
          findsOneWidget,
        );
      }
      expect(find.byType(NavigationDestination), findsNWidgets(5));
      expect(find.textContaining('Nothing is calculated yet'), findsOneWidget);
      await tester.tap(find.text('Analytics'));
      await tester.pumpAndSettle();
      expect(find.textContaining('made-up numbers'), findsOneWidget);
    });

    testWidgets('an invalid session returns to the welcome screen', (
      tester,
    ) async {
      _phone(tester);
      final auth = FakeAuth(session: FakeAuth.user);
      await _pump(tester, auth: auth, account: _completeAccount());
      expect(find.text('Your footprint overview'), findsOneWidget);
      await auth.signOut();
      await tester.pumpAndSettle();
      expect(find.text('Create account'), findsOneWidget);
    });

    for (final locale in ['en', 'tr']) {
      testWidgets('renders every tab in $locale at 2x text without overflow', (
        tester,
      ) async {
        _phone(tester, textScale: 2);
        final account = _completeAccount()
          ..profile = api.ProfileResponse(
            ageBand: api.AgeBand.n18plus,
            city: 'Ankara',
            countryCode: 'TR',
            language: locale == 'tr' ? api.Language.tr : api.Language.en,
            revision: 1,
            timezone: 'Europe/Istanbul',
            updatedAt: DateTime.utc(2026, 12, 16),
          );
        await _pump(
          tester,
          auth: FakeAuth(session: FakeAuth.user),
          account: account,
        );
        final tabs = find.byType(NavigationDestination);
        for (var i = 0; i < 5; i++) {
          await tester.tap(tabs.at(i));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('profile tab', () {
    testWidgets('theme choice is saved and applied', (tester) async {
      _phone(tester);
      final account = _completeAccount();
      await _pump(
        tester,
        auth: FakeAuth(session: FakeAuth.user),
        account: account,
      );
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(account.saved.single, {'expected_revision': 1, 'theme': 'dark'});
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
    });

    testWidgets('language choice switches the whole app to Turkish', (
      tester,
    ) async {
      _phone(tester);
      final account = _completeAccount();
      await _pump(
        tester,
        auth: FakeAuth(session: FakeAuth.user),
        account: account,
      );
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Türkçe'));
      await tester.pumpAndSettle();
      expect(account.saved.single, {'expected_revision': 1, 'language': 'tr'});
      expect(find.text('Ana sayfa'), findsOneWidget);
      expect(find.text('Giriş yap'), findsNothing);
    });

    testWidgets('a revision conflict reloads and shows a localized message', (
      tester,
    ) async {
      _phone(tester);
      final account = _completeAccount()..conflictOnce = true;
      await _pump(
        tester,
        auth: FakeAuth(session: FakeAuth.user),
        account: account,
      );
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Türkçe'));
      await tester.pumpAndSettle();
      expect(find.textContaining('changed somewhere else'), findsOneWidget);
    });

    testWidgets('sign-out clears the device settings', (tester) async {
      _phone(tester);
      final auth = FakeAuth(session: FakeAuth.user);
      await _pump(
        tester,
        auth: auth,
        account: _completeAccount(theme: api.Theme.dark),
        prefs: {'device.theme': 'dark', 'device.language': 'tr'},
      );
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      await _tapAfterScroll(tester, find.text('Sign out'));
      expect(auth.currentSession, isNull);
      expect(find.text('Create account'), findsOneWidget);
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.system);
    });

    testWidgets('deleting the account asks first, then deletes and signs out', (
      tester,
    ) async {
      _phone(tester);
      final auth = FakeAuth(session: FakeAuth.user);
      final account = _completeAccount();
      await _pump(tester, auth: auth, account: account);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      final delete = find.text('Delete account');
      await _tapAfterScroll(tester, delete);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(account.deleted, isFalse);
      await tester.tap(delete);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete everything'));
      await tester.pumpAndSettle();
      expect(account.deleted, isTrue);
      expect(auth.currentSession, isNull);
    });

    testWidgets('consents are all off, and research is not yet available', (
      tester,
    ) async {
      _phone(tester);
      await _pump(
        tester,
        auth: FakeAuth(session: FakeAuth.user),
        account: _completeAccount(),
      );
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await _tapAfterScroll(tester, find.text('Privacy and permissions'));
      final switches = tester.widgetList<SwitchListTile>(
        find.byType(SwitchListTile),
      );
      expect(switches, hasLength(3));
      expect(switches.every((s) => !s.value), isTrue);
      expect(switches.every((s) => s.onChanged == null), isTrue);
      expect(
        find.text(
          'Using CarbonLite never depends on these. Each one is separate, off by default, and you can withdraw it at any time.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a renewed token keeps the open form and its input', (
      tester,
    ) async {
      _phone(tester);
      final auth = FakeAuth(session: FakeAuth.user);
      final account = _completeAccount();
      await _pump(tester, auth: auth, account: account);
      account.loadDelay = const Duration(seconds: 1);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit profile'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Ankara');
      auth.renewToken();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Ankara'), findsOneWidget);
    });

    testWidgets('sign-out still clears settings after the page has closed', (
      tester,
    ) async {
      _phone(tester);
      final auth = FakeAuth(session: FakeAuth.user)
        ..signOutDelay = const Duration(seconds: 2);
      await _pump(
        tester,
        auth: auth,
        account: _completeAccount(theme: api.Theme.dark),
      );
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await _tapAfterScroll(tester, find.text('Sign out'));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.system);
    });

    testWidgets('under 13 can leave setup without filling in anything else', (
      tester,
    ) async {
      _phone(tester);
      final account = FakeAccount();
      await _pump(
        tester,
        auth: FakeAuth(session: FakeAuth.user),
        account: account,
      );
      await _tapAfterScroll(tester, find.text('Under 13'));
      await _tapAfterScroll(tester, find.widgetWithText(FilledButton, 'Save'));
      await tester.tap(find.widgetWithText(FilledButton, 'Delete account'));
      await tester.pumpAndSettle();
      expect(account.deleted, isTrue);
      expect(account.saved, isEmpty);
    });
  });
}
