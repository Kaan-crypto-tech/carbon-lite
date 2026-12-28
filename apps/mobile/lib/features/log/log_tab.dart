import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../l10n/app_localizations.dart';
import 'log_providers.dart';
import 'log_rules.dart';
import 'log_text.dart';

/// The food entries of one day.
class LogTab extends ConsumerWidget {
  const LogTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final day = ref.watch(selectedDayProvider);
    final catalog = ref.watch(foodCatalogProvider);
    final entries = ref.watch(dayEntriesProvider(day));
    final names = {
      for (final group in catalog.value?.groups ?? <api.FoodGroup>[])
        for (final food in group.foods) food.key: food.name,
    };
    final error = entries.error ?? catalog.error;
    void retry() {
      ref.invalidate(foodCatalogProvider);
      ref.invalidate(dayEntriesProvider);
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
            Semantics(
              header: true,
              child: Text(
                l10n.logTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 8),
            _DayBar(day: day),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => context.push('/log/food'),
              icon: const Icon(Icons.add),
              label: Text(l10n.logAdd),
            ),
            const SizedBox(height: 16),
            if (error != null) ...[
              ErrorBanner(error is AppFailure ? error : AppFailure.unknown),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: retry, child: Text(l10n.retry)),
            ] else if (entries.value == null || catalog.value == null)
              const Center(child: CircularProgressIndicator())
            else if (entries.requireValue.isEmpty)
              Text(l10n.logEmpty)
            else ...[
              if (entries.requireValue.any(
                (e) => e.result.reason == api.UncomputableReason.missingFactor,
              ))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(l10n.logNoFactors),
                ),
              for (final entry in entries.requireValue)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    names[entry.food.foodKey] == null
                        ? entry.food.foodKey
                        : nameText(context, names[entry.food.foodKey]!),
                  ),
                  subtitle: Text(
                    '${l10n.entrySummary(amountText(context, entry.food.amount, entry.food.unit), mealText(l10n, entry.food.meal))}\n'
                    '${resultText(context, entry.result)}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/log/food', extra: entry),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Moves between today and the seven days before it.
class _DayBar extends ConsumerWidget {
  const _DayBar({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = dayOf(ref.read(clockProvider)());
    final age = today.difference(day).inDays;
    void move(int days) => ref
        .read(selectedDayProvider.notifier)
        .select(day.add(Duration(days: days)));
    final date = DateFormat.MMMEd(localeName(context)).format(day);
    return Row(
      children: [
        IconButton(
          onPressed: age < editWindowDays ? () => move(-1) : null,
          icon: const Icon(Icons.chevron_left),
          tooltip: l10n.logPreviousDay,
        ),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              switch (age) {
                0 => '${l10n.logToday} · $date',
                1 => '${l10n.logYesterday} · $date',
                _ => date,
              },
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        IconButton(
          onPressed: age > 0 ? () => move(1) : null,
          icon: const Icon(Icons.chevron_right),
          tooltip: l10n.logNextDay,
        ),
      ],
    );
  }
}
