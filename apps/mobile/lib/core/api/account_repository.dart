import 'package:carbonlite_api/api.dart' as api;

import 'api_gateway.dart';
import 'patches.dart';

/// Profile, preferences, consent and deletion, as the UI uses them.
abstract class AccountRepository {
  Future<api.ProfileResponse> getProfile();

  Future<api.ProfileResponse> saveProfile(ProfilePatch patch);

  Future<api.PreferencesResponse> getPreferences();

  Future<api.PreferencesResponse> savePreferences(PreferencesPatch patch);

  Future<List<api.ConsentResponse>> listConsents(api.Language locale);

  Future<api.ConsentResponse> grantConsent(
    api.ConsentPurpose purpose,
    String documentId,
    api.Language locale,
  );

  Future<api.ConsentResponse> withdrawConsent(
    api.ConsentPurpose purpose,
    api.Language locale,
  );

  /// Deletes the signed-in account and all its data at once.
  Future<void> deleteAccount();
}

class ApiAccountRepository implements AccountRepository {
  ApiAccountRepository(this._gateway);

  final ApiGateway _gateway;

  @override
  Future<api.ProfileResponse> getProfile() =>
      _gateway.call(() => _gateway.profile.getProfile());

  @override
  Future<api.ProfileResponse> saveProfile(ProfilePatch patch) =>
      _gateway.call(() => _gateway.profile.updateProfile(patch));

  @override
  Future<api.PreferencesResponse> getPreferences() =>
      _gateway.call(() => _gateway.profile.getPreferences());

  @override
  Future<api.PreferencesResponse> savePreferences(PreferencesPatch patch) =>
      _gateway.call(() => _gateway.profile.updatePreferences(patch));

  @override
  Future<List<api.ConsentResponse>> listConsents(api.Language locale) async {
    final list = await _gateway.call(
      () => _gateway.consent.listConsents(locale: locale),
    );
    return list.items;
  }

  @override
  Future<api.ConsentResponse> grantConsent(
    api.ConsentPurpose purpose,
    String documentId,
    api.Language locale,
  ) => _gateway.call(
    () => _gateway.consent.grantConsent(
      purpose,
      api.ConsentGrant(documentId: documentId),
      locale: locale,
    ),
  );

  @override
  Future<api.ConsentResponse> withdrawConsent(
    api.ConsentPurpose purpose,
    api.Language locale,
  ) => _gateway.call(
    () => _gateway.consent.withdrawConsent(purpose, locale: locale),
  );

  @override
  Future<void> deleteAccount() async {
    await _gateway.call(
      () => _gateway.deletion.requestDeletion(
        api.DeletionRequest(kind: api.DeletionRequestKindEnum.account),
      ),
    );
  }
}
