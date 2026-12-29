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
