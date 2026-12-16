import 'dart:async';

import 'package:carbonlite_api/api.dart' as api;
import 'package:carbonlite/core/api/account_repository.dart';
import 'package:carbonlite/core/api/patches.dart';
import 'package:carbonlite/core/auth/auth_repository.dart';
import 'package:carbonlite/core/config.dart';
import 'package:carbonlite/core/failure.dart';
import 'package:carbonlite/core/providers.dart';
import 'package:carbonlite/app/app.dart';
import 'package:carbonlite/features/onboarding/timezone_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

class FakeAuth implements AuthRepository {
  FakeAuth({this._session});

  AuthSession? _session;
  final _controller = StreamController<AuthSession?>.broadcast();
  final calls = <String>[];
  AppFailure? signInFailure;
  bool refreshResult = false;

  /// Thrown by refresh(), for example when the server cannot be reached.
  AppFailure? refreshFailure;

  /// Time between ending the session and finishing sign-out, as on a phone.
  Duration signOutDelay = Duration.zero;

  /// The same user with a new access token, as after an hourly renewal.
  void renewToken() => _emit(
    const AuthSession(
      userId: 'user-1',
      email: 'synthetic@example.test',
      accessToken: 'token-2',
    ),
  );

  static const user = AuthSession(
    userId: 'user-1',
    email: 'synthetic@example.test',
    accessToken: 'token',
  );

  void _emit(AuthSession? session) {
    _session = session;
    _controller.add(session);
  }

  @override
  AuthSession? get currentSession => _session;

  @override
  Stream<AuthSession?> get sessionChanges async* {
    yield _session;
    yield* _controller.stream;
  }

  @override
  bool get googleAvailable => false;

  @override
  Future<void> signUp({
    required String email,
    required String password,
  }) async => calls.add('signUp:$email');

  @override
  Future<void> verifySignUpCode({
    required String email,
    required String code,
  }) async {
    calls.add('verify:$code');
    if (code != '123456') {
      throw const AppFailure(FailureKind.invalidCode, code: 'OTP_EXPIRED');
    }
    _emit(user);
  }

  @override
  Future<void> resendSignUpCode(String email) async => calls.add('resend');

  @override
  Future<void> signIn({required String email, required String password}) async {
    calls.add('signIn:$email');
    if (signInFailure != null) throw signInFailure!;
    _emit(user);
  }

  @override
  Future<void> signInWithGoogle() async => throw AppFailure.unknown;

  @override
  Future<bool> refresh() async {
    calls.add('refresh');
    if (refreshFailure != null) throw refreshFailure!;
    return refreshResult;
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    _emit(null);
    if (signOutDelay > Duration.zero) await Future<void>.delayed(signOutDelay);
  }
}

class FakeAccount implements AccountRepository {
  api.ProfileResponse profile = api.ProfileResponse(
    ageBand: null,
    city: null,
    countryCode: null,
    language: null,
    revision: 0,
    timezone: null,
    updatedAt: null,
  );
  api.PreferencesResponse preferences = api.PreferencesResponse(
    reminderEnabled: true,
    reminderTime: null,
    reminderWeekday: null,
    revision: 0,
    theme: api.Theme.system,
    updatedAt: null,
  );
  final saved = <Map<String, dynamic>>[];
  bool deleted = false;
  bool conflictOnce = false;

  /// Server response time for loading the profile.
  Duration loadDelay = Duration.zero;

  @override
  Future<api.ProfileResponse> getProfile() async {
    if (loadDelay > Duration.zero) await Future<void>.delayed(loadDelay);
    return profile;
  }

  @override
  Future<api.PreferencesResponse> getPreferences() async => preferences;

  @override
  Future<api.ProfileResponse> saveProfile(ProfilePatch patch) async {
    if (conflictOnce) {
      conflictOnce = false;
      throw const AppFailure(FailureKind.conflict, code: 'REVISION_CONFLICT');
    }
    saved.add(patch.toJson());
    profile = api.ProfileResponse(
      ageBand: patch.ageBandValue?.value ?? profile.ageBand,
      city: patch.cityValue != null ? patch.cityValue!.value : profile.city,
      countryCode: patch.countryCodeValue?.value ?? profile.countryCode,
      language: patch.languageValue?.value ?? profile.language,
      revision: profile.revision + 1,
      timezone: patch.timezoneValue?.value ?? profile.timezone,
      updatedAt: DateTime.utc(2026, 12, 16),
    );
    return profile;
  }

  @override
  Future<api.PreferencesResponse> savePreferences(
    PreferencesPatch patch,
  ) async {
    saved.add(patch.toJson());
    preferences = api.PreferencesResponse(
      reminderEnabled:
          patch.reminderEnabledValue?.value ?? preferences.reminderEnabled,
      reminderTime: preferences.reminderTime,
      reminderWeekday: preferences.reminderWeekday,
      revision: preferences.revision + 1,
      theme: patch.themeValue?.value ?? preferences.theme,
      updatedAt: DateTime.utc(2026, 12, 16),
    );
    return preferences;
  }

  @override
  Future<List<api.ConsentResponse>> listConsents(api.Language locale) async => [
    for (final purpose in api.ConsentPurpose.values)
      api.ConsentResponse(
        availableDocument: null,
        changedAt: null,
        granted: false,
        grantedVersion: null,
        purpose: purpose,
      ),
  ];

  @override
  Future<api.ConsentResponse> grantConsent(
    api.ConsentPurpose purpose,
    String documentId,
    api.Language locale,
  ) => throw UnimplementedError();

  @override
  Future<api.ConsentResponse> withdrawConsent(
    api.ConsentPurpose purpose,
    api.Language locale,
  ) => throw UnimplementedError();

  @override
  Future<void> deleteAccount() async => deleted = true;
}

Future<List<Override>> testOverrides({
  required FakeAuth auth,
  required FakeAccount account,
  Map<String, Object> initialPreferences = const {},
}) async {
  SharedPreferences.setMockInitialValues(initialPreferences);
  final preferences = await SharedPreferences.getInstance();
  return [
    appConfigProvider.overrideWithValue(
      const AppConfig(
        apiBaseUrl: 'http://api.test',
        supabaseUrl: 'http://supabase.test',
        supabasePublishableKey: 'key',
      ),
    ),
    sharedPreferencesProvider.overrideWithValue(preferences),
    authRepositoryProvider.overrideWithValue(auth),
    accountRepositoryProvider.overrideWithValue(account),
    deviceTimezoneProvider.overrideWith((ref) async => 'Europe/Istanbul'),
    availableTimezonesProvider.overrideWith(
      (ref) async => ['Europe/Istanbul', 'UTC'],
    ),
  ];
}

ProviderScope testApp(List<Override> overrides) => ProviderScope(
  retry: (_, _) => null,
  overrides: overrides,
  child: const CarbonLiteApp(),
);
