import 'dart:convert';
import 'dart:math';

import 'package:carbonlite/app/router.dart';
import 'package:carbonlite/app/theme/tokens.dart';
import 'package:carbonlite/core/api/api_gateway.dart';
import 'package:carbonlite/core/config.dart';
import 'package:carbonlite/core/failure.dart';
import 'package:carbonlite/core/api/patches.dart';
import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'helpers/fakes.dart';

/// WCAG 2.x relative luminance.
double _luminance(Color c) {
  double f(double v) =>
      v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double contrast(Color a, Color b) {
  final l1 = _luminance(a);
  final l2 = _luminance(b);
  final hi = l1 > l2 ? l1 : l2;
  final lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('contrast (DES-002, DES-014)', () {
    for (final entry in {
      'light': CarbonColors.light,
      'dark': CarbonColors.dark,
    }.entries) {
      final c = entry.value;
      test('${entry.key} text pairs reach 4.5:1', () {
        for (final pair in {
          'text/background': (c.text, c.background),
          'text/surface': (c.text, c.surface),
          'muted/background': (c.muted, c.background),
          'muted/surface': (c.muted, c.surface),
          'onPrimary/primary': (c.onPrimary, c.primary),
          'onPrimaryContainer/primaryContainer': (
            c.onPrimaryContainer,
            c.primaryContainer,
          ),
          'onError/error': (c.onError, c.error),
          'primary/background': (c.primary, c.background),
          'error/background': (c.error, c.background),
          'success/background': (c.success, c.background),
          'warning/background': (c.warning, c.background),
          'info/background': (c.info, c.background),
        }.entries) {
          expect(
            contrast(pair.value.$1, pair.value.$2),
            greaterThanOrEqualTo(4.5),
            reason: '${entry.key} ${pair.key}',
          );
        }
      });
      test('${entry.key} borders reach 3:1', () {
        expect(contrast(c.border, c.background), greaterThanOrEqualTo(3));
        expect(contrast(c.border, c.surface), greaterThanOrEqualTo(3));
      });
    }
  });

  group('AppConfig', () {
    const ok = {
      'API_BASE_URL': 'https://api.example.test/',
      'SUPABASE_URL': 'https://x.example.test',
      'SUPABASE_PUBLISHABLE_KEY': 'key',
    };
    test('accepts https and trims the trailing slash', () {
      final config = AppConfig.parse(ok, release: true);
      expect(config.apiBaseUrl, 'https://api.example.test');
      expect(config.googleWebClientId, isNull);
    });
    test('rejects cleartext in release but allows it in debug', () {
      final http = {...ok, 'API_BASE_URL': 'http://127.0.0.1:8000'};
      expect(() => AppConfig.parse(http, release: true), throwsStateError);
      expect(AppConfig.parse(http, release: false).apiBaseUrl, isNotEmpty);
    });
    test('names missing settings without printing values', () {
      expect(
        () =>
            AppConfig.parse({'API_BASE_URL': 'https://a.test'}, release: false),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            allOf(contains('SUPABASE_URL'), isNot(contains('a.test'))),
          ),
        ),
      );
    });
  });

  group('decideRedirect', () {
    String? go(
      String location, {
      bool sessionLoading = false,
      bool signedIn = false,
      bool profileLoading = false,
      bool? complete,
      bool? survey = true,
    }) => decideRedirect(
      location: location,
      sessionLoading: sessionLoading,
      signedIn: signedIn,
      profileLoading: profileLoading,
      profileComplete: complete,
      surveyComplete: survey,
    );
    test('waits on the splash while the session loads', () {
      expect(go('/home', sessionLoading: true), '/splash');
    });
    test('signed-out users only see the signed-out screens', () {
      expect(go('/home'), '/welcome');
      expect(go('/profile/consents'), '/welcome');
      expect(go('/sign-in'), isNull);
      expect(go('/verify?email=a%40b.test'), isNull);
    });
    test('signed-in users with an incomplete profile go to setup', () {
      expect(go('/home', signedIn: true, complete: false), '/setup');
      expect(go('/setup', signedIn: true, complete: false), isNull);
    });
    test('signed-in users with a profile leave the auth screens', () {
      expect(go('/sign-in', signedIn: true, complete: true), '/home');
      expect(go('/setup', signedIn: true, complete: true), '/home');
      expect(go('/log', signedIn: true, complete: true), isNull);
    });
    test('the first survey is required before the app opens', () {
      expect(
        go('/home', signedIn: true, complete: true, survey: false),
        '/survey',
      );
      expect(
        go('/setup', signedIn: true, complete: true, survey: false),
        '/survey',
      );
      expect(
        go('/survey', signedIn: true, complete: true, survey: false),
        isNull,
      );
      // Profile setup still comes first.
      expect(
        go('/home', signedIn: true, complete: false, survey: false),
        '/setup',
      );
    });
    test('a submitted survey opens the app and allows updates', () {
      expect(go('/survey', signedIn: true, complete: true), '/home');
      expect(go('/profile/habits', signedIn: true, complete: true), isNull);
    });
    test('an unknown survey state shows the splash', () {
      expect(
        go('/home', signedIn: true, complete: true, survey: null),
        '/splash',
      );
    });
    test('profile still loading shows the splash', () {
      expect(go('/home', signedIn: true, profileLoading: true), '/splash');
    });
  });

  group('AppFailure.fromApi', () {
    test('parses the error envelope', () {
      final failure = AppFailure.fromApi(
        api.ApiException(
          409,
          jsonEncode({
            'error': {
              'code': 'REVISION_CONFLICT',
              'message': 'x',
              'request_id': 'req-1',
              'details': {'current_revision': 4},
            },
          }),
        ),
      );
      expect(failure.kind, FailureKind.conflict);
      expect(failure.requestId, 'req-1');
      expect(failure.currentRevision, 4);
    });
    test('maps stable codes', () {
      for (final entry in {
        'AUTH_REQUIRED': FailureKind.unauthenticated,
        'VALIDATION_ERROR': FailureKind.validation,
        'SERVICE_UNAVAILABLE': FailureKind.unavailable,
        'RATE_LIMITED': FailureKind.rateLimited,
        'CONSENT_DOCUMENT_OUTDATED': FailureKind.conflict,
        'SURVEY_DEFINITION_OUTDATED': FailureKind.conflict,
        'INTERNAL_ERROR': FailureKind.other,
      }.entries) {
        final body = jsonEncode({
          'error': {'code': entry.key, 'message': 'm', 'request_id': 'r'},
        });
        expect(
          AppFailure.fromApi(api.ApiException(400, body)).kind,
          entry.value,
        );
      }
    });
    test('a body that is not the envelope falls back to the status', () {
      expect(
        AppFailure.fromApi(api.ApiException(401, '<html>')).kind,
        FailureKind.unauthenticated,
      );
      expect(
        AppFailure.fromApi(api.ApiException(502, 'bad gateway')).kind,
        FailureKind.unavailable,
      );
    });
    test('a transport error is a network failure', () {
      final inner = api.ApiException.withInner(
        400,
        'x',
        Exception('boom'),
        StackTrace.empty,
      );
      expect(AppFailure.fromApi(inner).kind, FailureKind.network);
    });
  });

  group('PATCH adapters (docs/API.md section 2)', () {
    test('send only the fields that were set', () {
      final json = ProfilePatch(
        expectedRevision: 3,
        languageValue: const Patch(api.Language.tr),
      ).toJson();
      expect(json, {'expected_revision': 3, 'language': 'tr'});
    });
    test('keep an explicit null different from an omitted field', () {
      final json = ProfilePatch(
        expectedRevision: 1,
        cityValue: const Patch(null),
      ).toJson();
      expect(json, {'expected_revision': 1, 'city': null});
    });
    test('preferences use wire names', () {
      final json = PreferencesPatch(
        expectedRevision: 0,
        themeValue: const Patch(api.Theme.dark),
        reminderWeekdayValue: const Patch(7),
        reminderTimeValue: const Patch('19:30:00'),
      ).toJson();
      expect(json, {
        'expected_revision': 0,
        'theme': 'dark',
        'reminder_weekday': 7,
        'reminder_time': '19:30:00',
      });
    });
  });

  group('ApiGateway', () {
    Map<String, String> envelope(String code) => {
      'content-type': 'application/json',
    };
    String body(String code) => jsonEncode({
      'error': {'code': code, 'message': 'm', 'request_id': 'r'},
    });
    const profileJson =
        '{"age_band":null,"city":null,"country_code":null,"language":null,"revision":0,"timezone":null,"updated_at":null}';

    test('sends the bearer token and parses the answer', () async {
      String? header;
      final gateway = ApiGateway(
        baseUrl: 'http://api.test',
        auth: FakeAuth(session: FakeAuth.user),
        httpClient: MockClient((request) async {
          header = request.headers['Authorization'];
          return http.Response(profileJson, 200, headers: envelope(''));
        }),
      );
      final profile = await gateway.call(() => gateway.profile.getProfile());
      expect(header, 'Bearer token');
      expect(profile.revision, 0);
    });

    test('renews an expired session once and retries', () async {
      var calls = 0;
      final auth = FakeAuth(session: FakeAuth.user)..refreshResult = true;
      final gateway = ApiGateway(
        baseUrl: 'http://api.test',
        auth: auth,
        httpClient: MockClient((request) async {
          calls++;
          return calls == 1
              ? http.Response(body('AUTH_REQUIRED'), 401, headers: envelope(''))
              : http.Response(profileJson, 200, headers: envelope(''));
        }),
      );
      await gateway.call(() => gateway.profile.getProfile());
      expect(calls, 2);
      expect(auth.calls, ['refresh']);
    });

    test('signs out when the session cannot be renewed', () async {
      final auth = FakeAuth(session: FakeAuth.user)..refreshResult = false;
      final gateway = ApiGateway(
        baseUrl: 'http://api.test',
        auth: auth,
        httpClient: MockClient(
          (request) async =>
              http.Response(body('AUTH_REQUIRED'), 401, headers: envelope('')),
        ),
      );
      await expectLater(
        gateway.call(() => gateway.profile.getProfile()),
        throwsA(
          isA<AppFailure>().having(
            (f) => f.kind,
            'kind',
            FailureKind.unauthenticated,
          ),
        ),
      );
      expect(auth.calls, ['refresh', 'signOut']);
      expect(auth.currentSession, isNull);
    });

    test('an unreachable server does not sign the user out', () async {
      final auth = FakeAuth(session: FakeAuth.user)
        ..refreshFailure = AppFailure.network;
      final gateway = ApiGateway(
        baseUrl: 'http://api.test',
        auth: auth,
        httpClient: MockClient(
          (request) async =>
              http.Response(body('AUTH_REQUIRED'), 401, headers: envelope('')),
        ),
      );
      await expectLater(
        gateway.call(() => gateway.profile.getProfile()),
        throwsA(
          isA<AppFailure>().having((f) => f.kind, 'kind', FailureKind.network),
        ),
      );
      expect(auth.calls, ['refresh']);
      expect(auth.currentSession, isNotNull);
    });

    test('a second 401 after renewal also signs out', () async {
      final auth = FakeAuth(session: FakeAuth.user)..refreshResult = true;
      final gateway = ApiGateway(
        baseUrl: 'http://api.test',
        auth: auth,
        httpClient: MockClient(
          (request) async =>
              http.Response(body('AUTH_REQUIRED'), 401, headers: envelope('')),
        ),
      );
      await expectLater(
        gateway.call(() => gateway.profile.getProfile()),
        throwsA(isA<AppFailure>()),
      );
      expect(auth.calls, ['refresh', 'signOut']);
    });

    test('does not call the server without a session', () async {
      var called = false;
      final gateway = ApiGateway(
        baseUrl: 'http://api.test',
        auth: FakeAuth(),
        httpClient: MockClient((request) async {
          called = true;
          return http.Response('', 200);
        }),
      );
      await expectLater(
        gateway.call(() => gateway.profile.getProfile()),
        throwsA(isA<AppFailure>()),
      );
      expect(called, isFalse);
    });

    test('turns a transport error into a network failure', () async {
      final gateway = ApiGateway(
        baseUrl: 'http://api.test',
        auth: FakeAuth(session: FakeAuth.user),
        httpClient: MockClient(
          (request) async => throw http.ClientException('down'),
        ),
      );
      await expectLater(
        gateway.call(() => gateway.profile.getProfile()),
        throwsA(
          isA<AppFailure>().having((f) => f.kind, 'kind', FailureKind.network),
        ),
      );
    });

    test('keeps a conflict with its reference', () async {
      final gateway = ApiGateway(
        baseUrl: 'http://api.test',
        auth: FakeAuth(session: FakeAuth.user),
        httpClient: MockClient(
          (request) async => http.Response(
            body('REVISION_CONFLICT'),
            409,
            headers: envelope(''),
          ),
        ),
      );
      await expectLater(
        gateway.call(() => gateway.profile.getProfile()),
        throwsA(
          isA<AppFailure>()
              .having((f) => f.kind, 'kind', FailureKind.conflict)
              .having((f) => f.requestId, 'requestId', 'r'),
        ),
      );
    });
  });
}
