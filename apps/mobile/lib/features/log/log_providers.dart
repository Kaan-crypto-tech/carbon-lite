import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;

import '../../core/failure.dart';
import '../../core/profile_controller.dart';
import '../../core/providers.dart';
import '../../core/storage/offline_cache.dart';
import '../onboarding/timezone_providers.dart';
import 'history_providers.dart';
import 'log_rules.dart';
import 'pending_queue.dart';

export '../../core/storage/offline_cache.dart' show clockProvider;

final foodCatalogProvider = FutureProvider<api.FoodCatalog>((ref) async {
  await ref.watch(sessionProvider.selectAsync((session) => session?.userId));
  return ref
      .read(offlineCacheProvider)
      .load(
        CacheEntry.foods,
        ref.read(consumptionRepositoryProvider).getFoodCatalog,
        api.FoodCatalog.fromJson,
      );
});

final transportCatalogProvider = FutureProvider<api.TransportCatalog>((
  ref,
) async {
  await ref.watch(sessionProvider.selectAsync((session) => session?.userId));
  return ref
      .read(offlineCacheProvider)
      .load(
        CacheEntry.modes,
        ref.read(consumptionRepositoryProvider).getTransportCatalog,
        api.TransportCatalog.fromJson,
      );
});

/// The day shown on the Home and Log tabs. Starts at today.
class SelectedDay extends Notifier<DateTime> {
  @override
  DateTime build() => dayOf(ref.read(clockProvider)());

  void select(DateTime day) => state = day;
}

final selectedDayProvider = NotifierProvider.autoDispose<SelectedDay, DateTime>(
  SelectedDay.new,
);

/// The days that can be shown and changed, with a day to spare on both sides
/// for a phone that passes midnight.
(DateTime start, DateTime end) _window(Ref ref) {
  final today = dayOf(ref.read(clockProvider)());
  return (
    today.subtract(const Duration(days: editWindowDays + 1)),
    today.add(const Duration(days: 2)),
  );
}

/// Whether a list loaded at [savedAt] says anything about [day].
bool _covers(DateTime start, DateTime? savedAt, DateTime day) =>
    !day.isBefore(start) &&
    (savedAt == null || !day.isAfter(dayOf(savedAt.toLocal())));

/// The entries of all recent days, loaded together so that every one of them
/// is there without a connection.
final _recentEntriesProvider = FutureProvider.autoDispose<_RecentEntries>((
  ref,
) async {
  // Never show one account's entries to the next one.
  await ref.watch(sessionProvider.selectAsync((session) => session?.userId));
  final (start, end) = _window(ref);
  final recent = await ref
      .read(offlineCacheProvider)
      .load(
        CacheEntry.entries,
        () async => _RecentEntries(
          start,
          await ref.read(consumptionRepositoryProvider).list(start, end),
        ),
        _RecentEntries.fromJson,
      );
  final savedAt = ref.read(stalenessProvider)[CacheEntry.entries];
  if (savedAt == null) {
    // The server answers, so waiting entries can go now.
    Future.microtask(() {
      if (ref.mounted) ref.read(pendingQueueProvider.notifier).send();
    });
  }
  return recent.at(savedAt);
});

class _RecentEntries {
  const _RecentEntries(this.start, this.entries, [this.savedAt]);

  static _RecentEntries? fromJson(Object? json) => json is! Map<String, dynamic>
      ? null
      : _RecentEntries(
          DateTime.parse(json['start'] as String),
          api.ActivityResponse.listFromJson(json['entries']),
        );

  final DateTime start;
  final List<api.ActivityResponse> entries;

  /// Null if the server just sent them.
  final DateTime? savedAt;

  _RecentEntries at(DateTime? savedAt) =>
      _RecentEntries(start, entries, savedAt);

  Map<String, Object?> toJson() => {
    'start': start.toIso8601String(),
    'entries': entries,
  };
}

/// The confirmed entries of a day. Null if the phone holds nothing about it
/// and the server cannot be reached: that is not an empty day.
final dayEntriesProvider = FutureProvider.autoDispose
    .family<List<api.ActivityResponse>?, DateTime>((ref, day) async {
      final recent = await ref.watch(_recentEntriesProvider.future);
      if (!_covers(recent.start, recent.savedAt, day)) return null;
      return [
        for (final entry in recent.entries)
          if (dayOf(entry.localDate) == day) entry,
      ];
    });

/// Favourites and routines, by name. None of them is an entry.
final routinesProvider = FutureProvider<List<api.RoutineResponse>>((ref) async {
  await ref.watch(sessionProvider.selectAsync((session) => session?.userId));
  return ref
      .read(offlineCacheProvider)
      .load(
        CacheEntry.routines,
        ref.read(routineRepositoryProvider).list,
        api.RoutineResponse.listFromJson,
      );
});

/// The phone's time zone, or the one of the profile.
Future<String> entryTimezone(WidgetRef ref) async {
  try {
    return await ref.read(deviceTimezoneProvider.future);
  } on Object {
    final profile = ref.read(profileControllerProvider).value?.profile;
    if (profile?.timezone == null) throw AppFailure.unknown;
    return profile!.timezone!;
  }
}

final _recentFootprintsProvider =
    FutureProvider.autoDispose<List<api.DayFootprint>>((ref) async {
      await ref.watch(
        sessionProvider.selectAsync((session) => session?.userId),
      );
      final (start, end) = _window(ref);
      return ref
          .read(offlineCacheProvider)
          .load(
            CacheEntry.footprints,
            () =>
                ref.read(consumptionRepositoryProvider).footprints(start, end),
            api.DayFootprint.listFromJson,
          );
    });

/// The estimated total of one day, added up by the server. Null if the phone
/// holds none for it and the server cannot be reached.
final dayFootprintProvider = FutureProvider.autoDispose
    .family<api.DayFootprint?, DateTime>((ref, day) async {
      final footprints = await ref.watch(_recentFootprintsProvider.future);
      final savedAt = ref.read(stalenessProvider)[CacheEntry.footprints];
      for (final footprint in footprints) {
        if (dayOf(footprint.localDate) == day && _covers(day, savedAt, day)) {
          return footprint;
        }
      }
      return null;
    });

/// Entries and totals change together, on every day an entry may have moved
/// between. Pass `ref.invalidate`.
void invalidateDays(void Function(ProviderOrFamily provider) invalidate) {
  invalidate(_recentEntriesProvider);
  invalidate(_recentFootprintsProvider);
  invalidate(historyProvider);
}
