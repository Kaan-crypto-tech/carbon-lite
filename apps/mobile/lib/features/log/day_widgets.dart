import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'log_providers.dart';
import 'log_rules.dart';
import 'log_text.dart';

/// Moves between today and the seven days before it.
class DayBar extends ConsumerWidget {
  const DayBar({required this.day, super.key});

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

/// Adds an entry to the day on screen.
class AddEntryButtons extends StatelessWidget {
  const AddEntryButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: () => context.push('/log/food'),
          icon: const Icon(Icons.restaurant_outlined),
          label: Text(l10n.logAdd),
        ),
        FilledButton.icon(
          onPressed: () => context.push('/log/trip'),
          icon: const Icon(Icons.directions_outlined),
          label: Text(l10n.logAddTrip),
        ),
      ],
    );
  }
}

/// One entry with its result. Opens the entry.
class EntryTile extends StatelessWidget {
  const EntryTile({
    required this.entry,
    required this.foods,
    required this.modes,
    super.key,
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
        : tripText(context, trip!);
    final avoided = entry.comparison?.kgCo2e;
    final alternative = trip?.insteadOf?.mode;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        food != null ? Icons.restaurant_outlined : Icons.directions_outlined,
      ),
      title: Text(title),
      subtitle: Text(
        [
          detail,
          resultText(context, entry.result),
          // Named as the other way of travelling, never as a deduction.
          if (avoided != null && alternative != null)
            l10n.comparisonShort(
              name(modes, alternative),
              kgText(context, avoided),
            ),
        ].join('\n'),
      ),
      isThreeLine: true,
      trailing: const Icon(Icons.chevron_right),
      onTap: () =>
          context.push(food != null ? '/log/food' : '/log/trip', extra: entry),
    );
  }
}

Map<String, api.LocalizedName> foodNames(api.FoodCatalog? catalog) => {
  for (final group in catalog?.groups ?? <api.FoodGroup>[])
    for (final food in group.foods) food.key: food.name,
};

Map<String, api.LocalizedName> modeNames(api.TransportCatalog? catalog) => {
  for (final mode in catalog?.modes ?? <api.TransportMode>[])
    mode.key: mode.name,
};
