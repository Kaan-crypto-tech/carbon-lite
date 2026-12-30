import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../l10n/app_localizations.dart';
import 'day_widgets.dart';
import 'entry_template.dart';
import 'food_entry_page.dart';
import 'log_providers.dart';
import 'log_text.dart';
import 'template_text.dart';
import 'trip_entry_page.dart';

/// "Mon, Tue" for ISO weekdays. 1 January 2024 was a Monday.
String weekdaysText(BuildContext context, List<int> days) => [
  for (final day in days)
    DateFormat.E(localeName(context)).format(DateTime(2024, 1, day)),
].join(', ');

/// Favourites and routines. A tap opens the filled form; the pencil edits.
class RoutinesPage extends ConsumerWidget {
  const RoutinesPage({super.key});

  Future<void> _create(BuildContext context, {required bool food}) async {
    final template = await Navigator.of(context).push<EntryTemplate>(
      MaterialPageRoute(
        builder: (_) => food
            ? const FoodEntryPage(templateOnly: true)
            : const TripEntryPage(templateOnly: true),
      ),
    );
    if (template != null && context.mounted) {
      await context.push('/log/routine', extra: template);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final routines = ref.watch(routinesProvider);
    final foods = foodNames(ref.watch(foodCatalogProvider).value);
    final modes = modeNames(ref.watch(transportCatalogProvider).value);
    final error = routines.error;
    final items = routines.value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.routinesTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _create(context, food: true),
                  icon: const Icon(Icons.restaurant_outlined),
                  label: Text(l10n.routineNewFood),
                ),
                OutlinedButton.icon(
                  onPressed: () => _create(context, food: false),
                  icon: const Icon(Icons.directions_outlined),
                  label: Text(l10n.routineNewTrip),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (error != null) ...[
              ErrorBanner(error is AppFailure ? error : AppFailure.unknown),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => ref.invalidate(routinesProvider),
                child: Text(l10n.retry),
              ),
            ] else if (items == null)
              const Center(child: CircularProgressIndicator())
            else if (items.isEmpty)
              Text(l10n.routinesEmpty)
            else ...[
              Text(l10n.routinesHelp),
              for (final routine in items)
                _tile(context, l10n, routine, foods, modes),
            ],
          ],
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    AppLocalizations l10n,
    api.RoutineResponse routine,
    Map<String, api.LocalizedName> foods,
    Map<String, api.LocalizedName> modes,
  ) {
    final template = EntryTemplate.fromRoutine(routine);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        routine.weekdays.isEmpty ? Icons.star_outline : Icons.event_repeat,
      ),
      title: Text(routine.name),
      subtitle: Text(
        [
          templateText(context, template, foods: foods, modes: modes),
          if (routine.weekdays.isNotEmpty)
            weekdaysText(context, routine.weekdays),
        ].join('\n'),
      ),
      trailing: IconButton(
        onPressed: () => context.push('/log/routine', extra: routine),
        icon: const Icon(Icons.edit_outlined),
        tooltip: l10n.routineEdit,
      ),
      // Back leads to the Log tab, where the new entry is.
      onTap: () => context.pushReplacement(template.path, extra: template),
    );
  }
}
