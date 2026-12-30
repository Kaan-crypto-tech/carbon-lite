import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_repository.dart';
import '../failure.dart';
import '../providers.dart';
import 'secure_store.dart';

/// Replaced in tests.
final secureStoreProvider = Provider<SecureStore>(
  (ref) => PlatformSecureStore(),
);

/// Replaced in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// What is kept for use without a connection.
enum CacheEntry {
  profile,
  preferences,
  survey,
  foods,
  modes,
  entries,
  footprints,
  history,
  routines,
}

/// The parts on screen that come from the phone, with the time they were
/// loaded. Empty while the server answers.
class Staleness extends Notifier<Map<CacheEntry, DateTime>> {
  @override
  Map<CacheEntry, DateTime> build() => const {};

  void set(CacheEntry entry, DateTime? savedAt) {
    if (state[entry] == savedAt) return;
    state = {
      for (final MapEntry(:key, :value) in state.entries)
        if (key != entry) key: value,
      entry: ?savedAt,
    };
  }
}

final stalenessProvider =
    NotifierProvider<Staleness, Map<CacheEntry, DateTime>>(Staleness.new);

/// A connection problem, as opposed to an answer from the server.
bool isConnectionFailure(AppFailure failure) =>
    failure.kind == FailureKind.network ||
    failure.kind == FailureKind.unavailable;

typedef Cached<T> = ({T value, DateTime savedAt});

/// The last answers of the server, encrypted and bound to one account. The
/// server stays the authority: a copy is used only when it cannot be reached.
class OfflineCache {
  OfflineCache({
    required this._store,
    required this._auth,
    required this._now,
    required this._report,
    this.patience = const Duration(seconds: 4),
  });

  final SecureStore _store;
  final AuthRepository _auth;
  final DateTime Function() _now;
  final void Function(CacheEntry entry, DateTime? savedAt) _report;

  /// How long to wait for the server when there is a copy to show instead.
  final Duration patience;

  static String _key(CacheEntry entry) => 'carbonlite.cache.${entry.name}';

  String? get _userId => _auth.currentSession?.userId;

  /// The server's answer, or the copy if the server cannot be reached.
  /// Without a copy the failure is passed on.
  Future<T> load<T extends Object>(
    CacheEntry entry,
    Future<T> Function() remote,
    T? Function(Object? json) decode,
  ) async {
    final userId = _userId;
    final copy = await read(entry, decode);
    try {
      final value = await (copy == null
          ? remote()
          : remote().timeout(patience));
      if (userId == _userId) await save(entry, value);
      _report(entry, null);
      return value;
    } on TimeoutException {
      _report(entry, copy!.savedAt);
      return copy.value;
    } on AppFailure catch (failure) {
      if (copy == null || !isConnectionFailure(failure)) rethrow;
      _report(entry, copy.savedAt);
      return copy.value;
    }
  }

  Future<Cached<T>?> read<T extends Object>(
    CacheEntry entry,
    T? Function(Object? json) decode,
  ) async {
    try {
      final text = await _store.read(_key(entry));
      if (text == null) return null;
      final json = jsonDecode(text) as Map<String, dynamic>;
      // Another account's copy is never used.
      if (json['user_id'] != _userId || _userId == null) return null;
      final value = decode(json['value']);
      return value == null
          ? null
          : (value: value, savedAt: DateTime.parse(json['saved_at'] as String));
    } on Object {
      // Written by another version of the app, or damaged: load it again.
      return null;
    }
  }

  Future<void> save(CacheEntry entry, Object value) async {
    final userId = _userId;
    if (userId == null) return;
    try {
      await _store.write(
        _key(entry),
        jsonEncode({
          'user_id': userId,
          'saved_at': _now().toUtc().toIso8601String(),
          'value': value,
        }),
      );
    } on Exception {
      // Without a copy the app only works less well offline.
    }
  }

  Future<void> clear() async {
    for (final entry in CacheEntry.values) {
      await _store.delete(_key(entry));
      _report(entry, null);
    }
  }
}

final offlineCacheProvider = Provider<OfflineCache>(
  (ref) => OfflineCache(
    store: ref.watch(secureStoreProvider),
    auth: ref.watch(authRepositoryProvider),
    now: ref.watch(clockProvider),
    report: (entry, savedAt) {
      if (ref.mounted) ref.read(stalenessProvider.notifier).set(entry, savedAt);
    },
  ),
);
