import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'log_rules.dart';

/// Replaced in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final foodCatalogProvider = FutureProvider<api.FoodCatalog>((ref) async {
  await ref.watch(sessionProvider.selectAsync((session) => session?.userId));
  return ref.read(consumptionRepositoryProvider).getFoodCatalog();
});

final transportCatalogProvider = FutureProvider<api.TransportCatalog>((
  ref,
) async {
  await ref.watch(sessionProvider.selectAsync((session) => session?.userId));
  return ref.read(consumptionRepositoryProvider).getTransportCatalog();
});

/// The day shown on the Log tab. Starts at today.
class SelectedDay extends Notifier<DateTime> {
  @override
  DateTime build() => dayOf(ref.read(clockProvider)());

  void select(DateTime day) => state = day;
}

final selectedDayProvider = NotifierProvider.autoDispose<SelectedDay, DateTime>(
  SelectedDay.new,
);

final dayEntriesProvider = FutureProvider.autoDispose
    .family<List<api.ActivityResponse>, DateTime>((ref, day) async {
      // Never show one account's entries to the next one.
      await ref.watch(
        sessionProvider.selectAsync((session) => session?.userId),
      );
      return ref
          .read(consumptionRepositoryProvider)
          .list(day, day.add(const Duration(days: 1)));
    });
