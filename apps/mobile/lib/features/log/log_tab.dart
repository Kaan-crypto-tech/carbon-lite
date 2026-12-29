import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../l10n/app_localizations.dart';
import 'day_widgets.dart';
import 'log_providers.dart';
import 'log_text.dart';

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
    final foods = {
      for (final group in catalog.value?.groups ?? <api.FoodGroup>[])
        for (final food in group.foods) food.key: food.name,
    };
    final modes = {
      for (final mode in transport.value?.modes ?? <api.TransportMode>[])
        mode.key: mode.name,
    };
    final error = entries.error ?? catalog.error ?? transport.error;
    void retry() {
      ref.invalidate(foodCatalogProvider);
      ref.invalidate(transportCatalogProvider);
      invalidateDays(ref.invalidate);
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
            DayBar(day: day),
            const SizedBox(height: 8),
            const AddEntryButtons(),
            const SizedBox(height: 16),
            if (error != null) ...[
              ErrorBanner(error is AppFailure ? error : AppFailure.unknown),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: retry, child: Text(l10n.retry)),
            ] else if (entries.value == null ||
                catalog.value == null ||
                transport.value == null)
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
                _EntryTile(entry: entry, foods: foods, modes: modes),
            ],
          ],
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.foods,
    required this.modes,
  });

  final api.ActivityResponse entry;
  final Map<String, api.LocalizedName> foods;
  final Map<String, api.LocalizedName> modes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final food = entry.food;
    final trip = entry.transport;
    String name(Map<String, api.LocalizedName> names, String key) =>
        names[key] == null ? key : nameText(context, names[key]!);
    final title = food != null
        ? name(foods, food.foodKey)
        : name(modes, trip!.mode);
    final detail = food != null
        ? l10n.entrySummary(
            amountText(context, food.amount, food.unit),
            mealText(l10n, food.meal),
          )
        : distanceText(context, trip!.distanceKm);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        food != null ? Icons.restaurant_outlined : Icons.directions_outlined,
      ),
      title: Text(title),
      subtitle: Text('$detail\n${resultText(context, entry.result)}'),
      isThreeLine: true,
      trailing: const Icon(Icons.chevron_right),
      onTap: () =>
          context.push(food != null ? '/log/food' : '/log/trip', extra: entry),
    );
  }
}
