import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/storage/offline_cache.dart';
import 'entry_template.dart';
import 'log_providers.dart';

/// A new entry that the server has not confirmed. It counts for nothing yet.
class PendingEntry {
  const PendingEntry({
    required this.id,
    required this.operationId,
    required this.day,
    required this.timezone,
    required this.template,
    this.rejection,
  });

  /// The entry's ID on the server, too: sending it twice makes one entry.
  final String id;
  final String operationId;
  final DateTime day;
  final String timezone;
  final EntryTemplate template;

  /// Why the server refused it. It is not sent again until the user acts.
  final FailureKind? rejection;

  PendingEntry rejected(FailureKind kind) => PendingEntry(
    id: id,
    operationId: operationId,
    day: day,
    timezone: timezone,
    template: template,
    rejection: kind,
  );

  api.ActivityCreate get request => api.ActivityCreate(
    id: id,
    operationId: operationId,
    category: template.category,
    localDate: day,
    timezone: timezone,
    provenance: template.provenance,
    food: template.food,
    transport: template.transportEntry,
    routineId: template.routineId,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'operation_id': operationId,
    'day': day.toIso8601String(),
    'timezone': timezone,
    'template': template.toJson(),
    'rejection': rejection?.name,
  };

  static PendingEntry? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final template = EntryTemplate.fromJson(json['template']);
    if (template == null) return null;
    return PendingEntry(
      id: json['id'] as String,
      operationId: json['operation_id'] as String,
      day: DateTime.parse(json['day'] as String),
      timezone: json['timezone'] as String,
      template: template,
      rejection: FailureKind.values.asNameMap()[json['rejection']],
    );
  }
}

/// New entries kept encrypted on the phone until the server confirms them.
///
/// They are sent while the app is open: after a successful load, on request,
/// and after pauses that grow while the server stays out of reach.
class PendingQueue extends AsyncNotifier<List<PendingEntry>> {
  static const _key = 'carbonlite.pending';
  static const maximumEntries = 100;
  static const _firstPause = Duration(seconds: 15);
  static const _longestPause = Duration(minutes: 5);

  String? _userId;
  Timer? _timer;
  Duration _pause = _firstPause;
  bool _sending = false;

  /// Changes run one after another, so none overwrites another.
  Future<void> _changes = Future.value();

  @override
  Future<List<PendingEntry>> build() async {
    ref.onDispose(() => _timer?.cancel());
    _userId = await ref.watch(
      sessionProvider.selectAsync((session) => session?.userId),
    );
    final entries = (await _stored())[_userId] ?? const [];
    if (entries.any((entry) => entry.rejection == null)) _wait();
    return entries;
  }

  /// Every account's entries. Those of another account are kept but not shown.
  Future<Map<String, List<PendingEntry>>> _stored() async {
    // A failed read is passed on: writing after it would lose the entries.
    final text = await ref.read(secureStoreProvider).read(_key);
    if (text == null) return {};
    return {
      for (final MapEntry(:key, :value)
          in (jsonDecode(text) as Map<String, dynamic>).entries)
        key: [for (final item in value as List) ?PendingEntry.fromJson(item)],
    };
  }

  /// Applies a change and returns only once it is stored.
  Future<void> _change(
    String? userId,
    List<PendingEntry> Function(List<PendingEntry> entries) apply,
  ) {
    if (userId == null) return Future.value();
    final change = _changes.then((_) async {
      final all = await _stored();
      final entries = apply(all[userId] ?? const []);
      entries.isEmpty ? all.remove(userId) : all[userId] = entries;
      final store = ref.read(secureStoreProvider);
      all.isEmpty
          ? await store.delete(_key)
          : await store.write(_key, jsonEncode(all));
      if (ref.mounted && userId == _userId) state = AsyncData(entries);
    });
    // A failed change must not block the next one.
    _changes = change.catchError((Object _) {});
    return change;
  }

  /// Keeps an entry for later. False if the phone holds too many already.
  Future<bool> add(PendingEntry entry) async {
    await future;
    var added = false;
    await _change(_userId, (entries) {
      final others = [
        for (final other in entries)
          if (other.id != entry.id) other,
      ];
      added = others.length < maximumEntries;
      return added ? [...others, entry] : entries;
    });
    if (added) _wait();
    return added;
  }

  Future<void> remove(String id) async {
    await future;
    await _change(
      _userId,
      (entries) => [
        for (final entry in entries)
          if (entry.id != id) entry,
      ],
    );
  }

  /// Sends what waits, oldest first. Stops when the server is out of reach.
  Future<void> send() async {
    if (_sending) return;
    _sending = true;
    _timer?.cancel();
    var changed = false;
    try {
      while (true) {
        // Read again each time: the user may have changed or deleted an entry,
        // or signed out, while another one was on its way.
        final waiting = (await future).where((e) => e.rejection == null);
        if (waiting.isEmpty) break;
        final entry = waiting.first;
        final userId = _userId;
        FailureKind? rejection;
        try {
          await ref.read(consumptionRepositoryProvider).create(entry.request);
        } on AppFailure catch (failure) {
          if (isConnectionFailure(failure) ||
              failure.kind == FailureKind.rateLimited ||
              failure.kind == FailureKind.unauthenticated) {
            _waitLonger();
            return;
          }
          // "Not found" answers a repeated request whose entry was deleted
          // since. Sending it anew would bring it back.
          if (failure.kind != FailureKind.notFound) rejection = failure.kind;
        }
        await _settle(userId, entry, rejection);
        changed = true;
      }
      _pause = _firstPause;
    } on Exception {
      // The phone's storage failed. The IDs make sending again harmless.
      _waitLonger();
    } finally {
      _sending = false;
      if (changed && ref.mounted) invalidateDays(ref.invalidate);
    }
  }

  /// Removes a confirmed entry or marks a refused one, unless the user has
  /// changed it meanwhile.
  Future<void> _settle(
    String? userId,
    PendingEntry sent,
    FailureKind? rejection,
  ) => _change(
    userId,
    (entries) => [
      for (final entry in entries)
        if (entry.operationId != sent.operationId)
          entry
        else if (rejection != null)
          entry.rejected(rejection),
    ],
  );

  void _waitLonger() {
    _pause = _pause * 2 > _longestPause ? _longestPause : _pause * 2;
    _wait();
  }

  void _wait() {
    _timer?.cancel();
    // Up to a quarter longer, so that phones do not all return at once.
    _timer = Timer(_pause * (1 + Random().nextDouble() / 4), send);
  }

  /// Forgets the entries of an account that has signed out.
  Future<void> clear(String userId) => _change(userId, (_) => const []);
}

final pendingQueueProvider =
    AsyncNotifierProvider<PendingQueue, List<PendingEntry>>(PendingQueue.new);

/// Logs a new entry, or keeps it on the phone if the server cannot be reached.
/// Returns whether the server has confirmed it.
Future<bool> logOrKeep(WidgetRef ref, PendingEntry entry) async {
  // The page may be closed while the request runs, which ends its ref.
  final repository = ref.read(consumptionRepositoryProvider);
  final queue = ref.read(pendingQueueProvider.notifier);
  try {
    await repository.create(entry.request);
  } on AppFailure catch (failure) {
    if (!isConnectionFailure(failure)) rethrow;
    // The request may have arrived. Its IDs stay the same, so sending it
    // again cannot make a second entry.
    var kept = false;
    try {
      kept = await queue.add(entry);
    } on Exception {
      // The phone's storage failed: the form keeps the entry instead.
    }
    if (!kept) rethrow;
    return false;
  }
  try {
    // It may have waited here until now.
    await queue.remove(entry.id);
  } on Exception {
    // Sending it once more changes nothing.
  }
  return true;
}
