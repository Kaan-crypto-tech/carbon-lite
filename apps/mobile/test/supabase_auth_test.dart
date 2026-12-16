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

  test('Google sign-in reports when it is not configured', () async {
    final repository = _repository(_error(500, 'unused'));
    expect(repository.googleAvailable, isFalse);
    await expectLater(
      repository.signInWithGoogle(),
      _fails(FailureKind.notConfigured),
    );
  });
}
