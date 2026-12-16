/// The signed-in account as far as the UI needs to know it.
class AuthSession {
  const AuthSession({
    required this.userId,
    required this.email,
    required this.accessToken,
  });

  final String userId;
  final String? email;
  final String accessToken;
}

/// Sign-in and session handling. Methods throw AppFailure only.
abstract class AuthRepository {
  AuthSession? get currentSession;

  /// Emits the current session first, then every change. Null means signed out.
  Stream<AuthSession?> get sessionChanges;

  /// Creates the account and sends a 6-digit code to the address.
  Future<void> signUp({required String email, required String password});

  Future<void> verifySignUpCode({required String email, required String code});

  Future<void> resendSignUpCode(String email);

  Future<void> signIn({required String email, required String password});

  Future<void> signInWithGoogle();

  bool get googleAvailable;

  /// Tries to renew the session. False if the server rejected it; throws a
  /// network failure if the server could not be reached, which is no reason
  /// to sign out.
  Future<bool> refresh();

  /// Ends the session on this device. Always succeeds locally.
  Future<void> signOut();
}
