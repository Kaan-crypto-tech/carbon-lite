import 'dart:async';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../failure.dart';
import 'auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client, {this._googleWebClientId});

  final supabase.SupabaseClient _client;
  final String? _googleWebClientId;
  Future<void>? _googleReady;

  static AuthSession? _map(supabase.Session? session) => session == null
      ? null
      : AuthSession(
          userId: session.user.id,
          email: session.user.email,
          accessToken: session.accessToken,
        );

  @override
  AuthSession? get currentSession => _map(_client.auth.currentSession);

  @override
  Stream<AuthSession?> get sessionChanges async* {
    yield currentSession;
    // A renewal that fails offline is reported here as a stream error. The
    // session itself is unchanged, so it must not look like a sign-out.
    yield* _client.auth.onAuthStateChange
        .handleError((Object _) {})
        .map((state) => _map(state.session));
  }

  @override
  bool get googleAvailable => _googleWebClientId != null;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on supabase.AuthException catch (error) {
      throw _failureFor(error);
    } on AppFailure {
      rethrow;
    } on Exception {
      // Network and platform errors. Their text is never shown.
      throw AppFailure.network;
    }
  }

  static AppFailure _failureFor(supabase.AuthException error) {
    if (error is supabase.AuthRetryableFetchException) {
      // Without a status the request never reached the server.
      return error.statusCode == null
          ? AppFailure.network
          : const AppFailure(FailureKind.unavailable, code: 'AUTH_UNAVAILABLE');
    }
    final code = error.code ?? '';
    final kind = switch (code) {
      'invalid_credentials' => FailureKind.invalidCredentials,
      'email_not_confirmed' => FailureKind.emailNotConfirmed,
      'otp_expired' || 'otp_disabled' => FailureKind.invalidCode,
      'weak_password' => FailureKind.weakPassword,
      'over_email_send_rate_limit' ||
      'over_request_rate_limit' => FailureKind.rateLimited,
      _ when error.statusCode == '429' => FailureKind.rateLimited,
      _ when error.statusCode == '422' && code.startsWith('validation') =>
        FailureKind.validation,
      _ => FailureKind.other,
    };
    return AppFailure(
      kind,
      code: code.isEmpty ? 'AUTH_ERROR' : code.toUpperCase(),
    );
  }

  @override
  Future<void> signUp({required String email, required String password}) =>
      _guard(() async {
        await _client.auth.signUp(email: email, password: password);
      });

  @override
  Future<void> verifySignUpCode({
    required String email,
    required String code,
  }) => _guard(() async {
    try {
      await _client.auth.verifyOTP(
        email: email,
        token: code,
        type: supabase.OtpType.signup,
      );
    } on supabase.AuthException catch (error) {
      // Wrong and expired codes come back with different texts. Treat both alike.
      final failure = _failureFor(error);
      if (failure.kind == FailureKind.other && error.statusCode == '403') {
        throw const AppFailure(FailureKind.invalidCode, code: 'INVALID_CODE');
      }
      rethrow;
    }
  });

  @override
  Future<void> resendSignUpCode(String email) => _guard(() async {
    await _client.auth.resend(type: supabase.OtpType.signup, email: email);
  });

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(() async {
        await _client.auth.signInWithPassword(email: email, password: password);
      });

  Future<void> _prepareGoogle() => _googleReady ??= GoogleSignIn.instance
      .initialize(serverClientId: _googleWebClientId);

  @override
  Future<void> signInWithGoogle() async {
    if (_googleWebClientId == null) {
      throw const AppFailure(
        FailureKind.notConfigured,
        code: 'GOOGLE_NOT_CONFIGURED',
      );
    }
    try {
      await _prepareGoogle();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw AppFailure.unknown;
      await _guard(() async {
        await _client.auth.signInWithIdToken(
          provider: supabase.OAuthProvider.google,
          idToken: idToken,
        );
      });
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw const AppFailure(FailureKind.cancelled, code: 'GOOGLE_CANCELLED');
      }
      throw AppFailure.unknown;
    }
  }

  @override
  Future<bool> refresh() async {
    try {
      final response = await _client.auth.refreshSession();
      return response.session != null;
    } on supabase.AuthRetryableFetchException catch (error) {
      throw _failureFor(error);
    } on supabase.AuthException {
      return false;
    } on Exception {
      throw AppFailure.network;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut(scope: supabase.SignOutScope.local);
    } on Exception {
      // The session is removed from this device even if the call fails.
    }
    if (_googleReady != null) {
      try {
        await GoogleSignIn.instance.signOut();
      } on Exception {
        // Nothing to clean up.
      }
    }
  }
}
