import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../core/storage/offline_cache.dart';
import '../../l10n/app_localizations.dart';
import 'day_widgets.dart';
import 'log_providers.dart';
import 'offline_widgets.dart';
import 'pending_page.dart';
import 'pending_queue.dart';
import 'routine_suggestions.dart';

/// The food entries and trips of one day.
class LogTab extends ConsumerWidget {
  const LogTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final day = ref.watch(selectedDayProvider);
    final catalog = ref.watch(foodCatalogProvider);
    final transport = ref.watch(transportCatalogProvider);
    final entries = ref.watch(dayEntriesProvider(day));
    final confirmed = entries.value ?? const <api.ActivityResponse>[];
    final pending = ref.watch(pendingQueueProvider).value ?? const [];
    final foods = foodNames(catalog.value);
    final modes = modeNames(transport.value);
    final error = entries.error ?? catalog.error ?? transport.error;
    void retry() {
      ref.invalidate(foodCatalogProvider);
      ref.invalidate(transportCatalogProvider);
      invalidateDays(ref.invalidate);
      ref.invalidate(routinesProvider);
    }

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          retry();
          try {
            await ref.read(dayEntriesProvider(day).future);
          } on AppFailure {
            // The page shows it.
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.logTitle,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => context.push('/log/favourites'),
                  icon: const Icon(Icons.star_outline),
                  tooltip: l10n.routinesTitle,
                ),
                TextButton.icon(
                  onPressed: () => context.push('/log/history'),
                  icon: const Icon(Icons.history),
                  label: Text(l10n.historyTitle),
                ),
              ],
            ),
            const SizedBox(height: 8),
            DayBar(day: day),
            const SizedBox(height: 8),
            const StaleNotice(CacheEntry.entries),
            const PendingNotice(),
            const AddEntryButtons(),
            const SizedBox(height: 16),
            // They are on the phone, so they show even if nothing else loads.
            for (final entry in pending)
              if (entry.day == day) PendingTile(entry),
            if (error != null) ...[
              ErrorBanner(error is AppFailure ? error : AppFailure.unknown),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: retry, child: Text(l10n.retry)),
            ] else if (!entries.hasValue ||
                catalog.value == null ||
                transport.value == null)
              const Center(child: CircularProgressIndicator())
            else ...[
              RoutineSuggestions(
                day: day,
                answered: {
                  for (final entry in confirmed) ?entry.routineId,
                  for (final entry in pending)
                    if (entry.day == day) ?entry.template.routineId,
                },
                foods: foods,
                modes: modes,
              ),
              if (entries.requireValue == null)
                Text(l10n.logNotOnPhone)
              else if (confirmed.isEmpty)
                Text(l10n.logEmpty),
              if (confirmed.any(
                (e) => e.result.reason == api.UncomputableReason.missingFactor,
              ))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(l10n.logNoFactors),
                ),
              for (final entry in confirmed)
                EntryTile(entry: entry, foods: foods, modes: modes),
            ],
          ],
        ),
      ),
    );
  }
}
