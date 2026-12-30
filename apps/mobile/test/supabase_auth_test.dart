import 'dart:convert';

import 'package:carbonlite/core/auth/supabase_auth_repository.dart';
import 'package:carbonlite/core/failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

SupabaseAuthRepository _repository(MockClientHandler handler) {
  final client = SupabaseClient(
    'http://supabase.test',
    'key',
    httpClient: MockClient(handler),
    authOptions: const AuthClientOptions(
      autoRefreshToken: false,
      authFlowType: AuthFlowType.implicit,
    ),
  );
  addTearDown(client.dispose);
  return SupabaseAuthRepository(client);
}

MockClientHandler _error(int status, String code) =>
    (request) async => http.Response(
      jsonEncode({'code': status, 'error_code': code, 'msg': 'server text'}),
      status,
      headers: {'content-type': 'application/json'},
      request: request,
    );

Matcher _fails(FailureKind kind) =>
    throwsA(isA<AppFailure>().having((f) => f.kind, 'kind', kind));

void main() {
  Future<void> signIn(SupabaseAuthRepository repository) =>
      repository.signIn(email: 'synthetic@example.test', password: 'password');

  test('maps sign-in errors to stable kinds', () async {
    for (final (status, code, kind) in [
      (400, 'invalid_credentials', FailureKind.invalidCredentials),
      (400, 'email_not_confirmed', FailureKind.emailNotConfirmed),
      (429, 'over_request_rate_limit', FailureKind.rateLimited),
    ]) {
      await expectLater(
        signIn(_repository(_error(status, code))),
        _fails(kind),
        reason: code,
      );
    }
  });

  test('maps a wrong or expired code', () async {
    await expectLater(
      _repository(_error(403, 'otp_expired'))
          .verifySignUpCode(email: 'synthetic@example.test', code: '000000'),
      _fails(FailureKind.invalidCode),
    );
  });

  test('separates no connection from an unavailable service', () async {
    await expectLater(
      signIn(_repository((_) async => throw http.ClientException('offline'))),
      _fails(FailureKind.network),
    );
    await expectLater(
      signIn(_repository(_error(503, 'unexpected_failure'))),
      _fails(FailureKind.unavailable),
    );
  });

  test('an expired session survives a start without a connection', () async {
    final client = SupabaseClient(
      'http://supabase.test',
      'key',
      httpClient: MockClient(
        (_) async => throw http.ClientException('offline'),
      ),
      authOptions: const AuthClientOptions(
        // As in the app. Without it an expired session ends at once.
        autoRefreshToken: true,
        authFlowType: AuthFlowType.implicit,
      ),
    );
    addTearDown(client.dispose);
    final repository = SupabaseAuthRepository(client);
    String part(Object json) =>
        base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
    final token = [
      part({'alg': 'HS256', 'typ': 'JWT'}),
      // Expired in 2020.
      part({'sub': 'user-1', 'exp': 1577836800}),
      'c3ludGhldGlj',
    ].join('.');
    final stored = jsonEncode({
      'access_token': token,
      'refresh_token': 'synthetic',
      'token_type': 'bearer',
      'expires_in': 3600,
      'expires_at': 1577836800,
      'user': {
        'id': 'user-1',
        'aud': 'authenticated',
        'email': 'synthetic@example.test',
        'app_metadata': <String, Object>{},
        'user_metadata': <String, Object>{},
        'created_at': '2020-01-01T00:00:00Z',
      },
    });
    // The two steps of a start, as supabase_flutter takes them.
    await client.auth.setInitialSession(stored);
    final seen = <String?>[];
    final subscription = repository.sessionChanges.listen(
      (session) => seen.add(session?.userId),
    );
    addTearDown(subscription.cancel);
    await expectLater(
      client.auth.recoverSession(stored),
      throwsA(isA<AuthRetryableFetchException>()),
    );
    await pumpEventQueue();
    expect(client.auth.currentSession!.isExpired, isTrue);
    expect(repository.currentSession?.userId, 'user-1');
    expect(seen, isNotEmpty);
    expect(seen, everyElement('user-1'));
  });

  test('Google sign-in reports when it is not configured', () async {
    final repository = _repository(_error(500, 'unused'));
    expect(repository.googleAvailable, isFalse);
    await expectLater(
      repository.signInWithGoogle(),
      _fails(FailureKind.notConfigured),
    );
  });
}
