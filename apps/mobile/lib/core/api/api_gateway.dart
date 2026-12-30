import 'dart:async';

import 'package:carbonlite_api/api.dart' as api;
import 'package:http/http.dart' as http;

import '../auth/auth_repository.dart';
import '../failure.dart';

/// Runs generated API calls with the user's token and turns every error into
/// an AppFailure. It renews an expired session once and signs out if that fails.
class ApiGateway {
  ApiGateway({
    required String baseUrl,
    required this._auth,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  }) {
    final bearer = api.HttpBearerAuth()
      ..accessToken = () => _auth.currentSession?.accessToken ?? '';
    client = api.ApiClient(basePath: baseUrl, authentication: bearer);
    if (httpClient != null) client.client = httpClient;
    profile = api.ProfileApi(client);
    consent = api.ConsentApi(client);
    deletion = api.DeletionApi(client);
    onboarding = api.OnboardingApi(client);
    catalogs = api.CatalogsApi(client);
    consumption = api.ConsumptionApi(client);
    footprints = api.FootprintsApi(client);
    routines = api.RoutinesApi(client);
  }

  final AuthRepository _auth;
  final Duration timeout;
  late final api.ApiClient client;
  late final api.ProfileApi profile;
  late final api.ConsentApi consent;
  late final api.DeletionApi deletion;
  late final api.OnboardingApi onboarding;
  late final api.CatalogsApi catalogs;
  late final api.ConsumptionApi consumption;
  late final api.FootprintsApi footprints;
  late final api.RoutinesApi routines;

  Future<T> call<T>(Future<T?> Function() request) async {
    try {
      return await _attempt(request);
    } on AppFailure catch (failure) {
      if (failure.kind != FailureKind.unauthenticated) rethrow;
      // The access token may simply have expired. Renew it once.
      if (!await _auth.refresh()) {
        await _auth.signOut();
        rethrow;
      }
      try {
        return await _attempt(request);
      } on AppFailure catch (second) {
        if (second.kind == FailureKind.unauthenticated) await _auth.signOut();
        rethrow;
      }
    }
  }

  Future<T> _attempt<T>(Future<T?> Function() request) async {
    if (_auth.currentSession == null) {
      throw const AppFailure(
        FailureKind.unauthenticated,
        code: 'AUTH_REQUIRED',
      );
    }
    try {
      final result = await request().timeout(timeout);
      if (result == null) throw AppFailure.unknown;
      return result;
    } on api.ApiException catch (error) {
      throw AppFailure.fromApi(error);
    } on TimeoutException {
      throw AppFailure.network;
    }
  }
}
