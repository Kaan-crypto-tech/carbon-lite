import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api/patches.dart';
import 'failure.dart';
import 'providers.dart';
import 'storage/offline_cache.dart';

/// Whether the required profile fields have been saved at least once.
bool isProfileComplete(api.ProfileResponse p) =>
    p.language != null &&
    p.countryCode != null &&
    p.timezone != null &&
    p.ageBand != null;

/// Profile and preferences of the signed-in account. Null while signed out.
///
/// The server is the source of truth: every save returns the stored copy,
/// and a revision conflict reloads the latest copy before it is reported.
class ProfileController extends AsyncNotifier<ProfileState?> {
  @override
  Future<ProfileState?> build() async {
    // Only a different user reloads the profile. The hourly token renewal also
    // emits a session, and reloading then would interrupt an open form.
    final userId = await ref.watch(
      sessionProvider.selectAsync((session) => session?.userId),
    );
    if (userId == null) return null;
    return _load();
  }

  Future<ProfileState> _load() async {
    final repository = ref.read(accountRepositoryProvider);
    final cache = ref.read(offlineCacheProvider);
    final profile = await cache.load(
      CacheEntry.profile,
      repository.getProfile,
      api.ProfileResponse.fromJson,
    );
    final preferences = await cache.load(
      CacheEntry.preferences,
      repository.getPreferences,
      api.PreferencesResponse.fromJson,
    );
    return (profile: profile, preferences: preferences);
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  Future<void> saveProfile(ProfilePatch Function(int revision) build) =>
      _save((current) async {
        final saved = await ref
            .read(accountRepositoryProvider)
            .saveProfile(build(current.profile.revision));
        return (profile: saved, preferences: current.preferences);
      });

  Future<void> savePreferences(PreferencesPatch Function(int revision) build) =>
      _save((current) async {
        final saved = await ref
            .read(accountRepositoryProvider)
            .savePreferences(build(current.preferences.revision));
        return (profile: current.profile, preferences: saved);
      });

  Future<void> _save(
    Future<ProfileState> Function(ProfileState current) action,
  ) async {
    final current = state.value;
    if (current == null) throw AppFailure.unknown;
    try {
      final saved = await action(current);
      state = AsyncData(saved);
      final cache = ref.read(offlineCacheProvider);
      await cache.save(CacheEntry.profile, saved.profile);
      await cache.save(CacheEntry.preferences, saved.preferences);
    } on AppFailure catch (failure) {
      if (failure.kind == FailureKind.conflict) {
        // Show the latest stored copy so the user can retry on top of it.
        try {
          state = AsyncData(await _load());
        } on AppFailure {
          // Keep the old copy; the original failure is more useful.
        }
      }
      rethrow;
    }
  }
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, ProfileState?>(
      ProfileController.new,
    );
