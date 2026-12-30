import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/uuid.dart';
import '../../l10n/app_localizations.dart';
import 'entry_template.dart';
import 'log_providers.dart';
import 'log_rules.dart';
import 'template_text.dart';

/// Routines to suggest for a day: planned for its weekday, not saved later
/// than it, and not yet answered by an entry.
List<api.RoutineResponse> suggestionsFor(
  DateTime day,
  List<api.RoutineResponse> routines,
  List<api.ActivityResponse> entries,
) {
  final answered = {for (final entry in entries) entry.routineId};
  return [
    for (final routine in routines)
      if (routine.weekdays.contains(day.weekday) &&
          !dayOf(routine.createdAt.toLocal()).isAfter(day) &&
          !answered.contains(routine.id))
        routine,
  ];
}

/// IDs of unanswered requests, so that a repeated tap after a lost answer
/// repeats the request instead of making a second entry.
final _attemptsProvider =
    Provider<Map<String, ({String id, String operationId})>>((ref) => {});

/// Asks about the day's routines. Nothing is logged without a tap.
class RoutineSuggestions extends ConsumerStatefulWidget {
  const RoutineSuggestions({
    required this.day,
    required this.entries,
    required this.foods,
    required this.modes,
    super.key,
  });

  final DateTime day;
  final List<api.ActivityResponse> entries;
  final Map<String, api.LocalizedName> foods;
  final Map<String, api.LocalizedName> modes;

  @override
  ConsumerState<RoutineSuggestions> createState() => _RoutineSuggestionsState();
}

class _RoutineSuggestionsState extends ConsumerState<RoutineSuggestions> {
  String? _saving;
  AppFailure? _failure;

  @override
  void didUpdateWidget(RoutineSuggestions old) {
    super.didUpdateWidget(old);
    if (old.day != widget.day) _failure = null;
  }

  Future<void> _save(api.RoutineResponse routine) async {
    final day = widget.day;
    final attempts = ref.read(_attemptsProvider);
    final key = '${routine.id}|$day|${routine.revision}';
    final attempt = attempts[key] ??= (id: newUuid(), operationId: newUuid());
    final template = EntryTemplate.fromRoutine(routine);
    setState(() {
      _saving = routine.id;
      _failure = null;
    });
    try {
      await ref
          .read(consumptionRepositoryProvider)
          .create(
            api.ActivityCreate(
              id: attempt.id,
              operationId: attempt.operationId,
              category: template.category,
              localDate: day,
              timezone: await entryTimezone(ref),
              provenance: template.provenance,
              food: template.food,
              transport: template.transportEntry,
              routineId: routine.id,
            ),
          );
      attempts.remove(key);
      invalidateDays(ref.invalidate);
    } on AppFailure catch (failure) {
      if (failure.kind != FailureKind.network) {
        attempts.remove(key);
        invalidateDays(ref.invalidate);
      }
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _saving = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final routines = ref.watch(routinesProvider);
    if (routines.hasError) {
      // The entries themselves are fine, so this stays a remark.
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(l10n.routinesFailed, style: small),
      );
    }
    final suggestions = suggestionsFor(
      widget.day,
      routines.value ?? const [],
      widget.entries,
    );
    if (suggestions.isEmpty && _failure == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_failure != null) ...[
          ErrorBanner(_failure!),
          const SizedBox(height: 8),
        ],
        if (suggestions.isNotEmpty) ...[
          Semantics(
            header: true,
            child: Text(
              l10n.suggestionTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Text(l10n.suggestionHelp, style: small),
        ],
        for (final routine in suggestions)
          Card(
            margin: const EdgeInsets.only(top: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    routine.name,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    templateText(
                      context,
                      EntryTemplate.fromRoutine(routine),
                      foods: widget.foods,
                      modes: widget.modes,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilledButton(
                        onPressed: _saving != null
                            ? null
                            : () => _save(routine),
                        child: Text(l10n.save),
                      ),
                      TextButton(
                        onPressed: _saving != null
                            ? null
                            : () {
                                final template = EntryTemplate.fromRoutine(
                                  routine,
                                  answers: true,
                                );
                                context.push(template.path, extra: template);
                              },
                        child: Text(l10n.suggestionEdit),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}
