import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/api/consumption_repository.dart';
import '../../core/failure.dart';
import '../../core/profile_controller.dart';
import '../../core/providers.dart';
import '../../core/uuid.dart';
import '../../l10n/app_localizations.dart';
import '../onboarding/timezone_providers.dart';
import 'log_providers.dart';
import 'log_rules.dart';
import 'log_text.dart';

/// Saving, retrying, correcting and deleting one entry, shared by the food
/// and trip forms. Each change keeps the form filled when it fails.
mixin EntryEditing<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  /// The stored entry, or null for a new one.
  api.ActivityResponse? entry;
  late DateTime day = ref.read(selectedDayProvider);
  final _newId = newUuid();

  bool busy = false;
  AppFailure? failure;

  /// The last request. Sending the same content again repeats its operation
  /// ID, so a lost answer never leads to a second entry.
  ({String content, String operationId})? _attempt;

  /// Puts a stored entry into the form.
  void fill(api.ActivityResponse entry);

  ConsumptionRepository get repository =>
      ref.read(consumptionRepositoryProvider);

  String _operationFor(String content) {
    if (_attempt?.content != content) {
      _attempt = (content: content, operationId: newUuid());
    }
    return _attempt!.operationId;
  }

  Future<bool> confirm(String title, String body, String action) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> pickDay() async {
    final today = dayOf(ref.read(clockProvider)());
    final first = today.subtract(const Duration(days: editWindowDays));
    final picked = await showDatePicker(
      context: context,
      initialDate: day.isBefore(first) ? first : day,
      firstDate: first,
      lastDate: today,
    );
    if (picked != null && mounted) setState(() => day = dayOf(picked));
  }

  Future<String> _timezone() async {
    try {
      return await ref.read(deviceTimezoneProvider.future);
    } on Object {
      final profile = ref.read(profileControllerProvider).value?.profile;
      if (profile?.timezone == null) throw AppFailure.unknown;
      return profile!.timezone!;
    }
  }

  /// Creates the entry or replaces the stored one. [content] must change
  /// whenever the request would.
  Future<void> saveEntry({
    required api.EntryProvenance provenance,
    api.FoodEntry? food,
    api.TransportEntry? transport,
    required List<Object?> content,
  }) => run(() async {
    final timezone = await _timezone();
    final current = entry;
    final operationId = _operationFor(
      [current?.revision, day, timezone, provenance, ...content].join('|'),
    );
    if (current == null) {
      await repository.create(
        api.ActivityCreate(
          id: _newId,
          operationId: operationId,
          category: food != null ? api.Category.food : api.Category.transport,
          localDate: day,
          timezone: timezone,
          provenance: provenance,
          food: food,
          transport: transport,
        ),
      );
    } else {
      await repository.update(
        current.id,
        api.ActivityUpdate(
          operationId: operationId,
          expectedRevision: current.revision,
          localDate: day,
          timezone: timezone,
          provenance: provenance,
          food: food,
          transport: transport,
        ),
      );
    }
    // Show the day the entry went to.
    ref.read(selectedDayProvider.notifier).select(day);
  });

  Future<void> deleteEntry() async {
    final l10n = AppLocalizations.of(context);
    final sure = await confirm(
      l10n.deleteEntry,
      l10n.deleteEntryBody,
      l10n.delete,
    );
    if (!sure || !mounted) return;
    final current = entry!;
    await run(
      () => repository.delete(
        current.id,
        operationId: _operationFor('delete|${current.revision}'),
        expectedRevision: current.revision,
      ),
    );
  }

  /// Runs a change and closes the page. On failure the form stays as it is.
  Future<void> run(Future<void> Function() change) async {
    setState(() {
      busy = true;
      failure = null;
    });
    try {
      await change();
      ref.invalidate(dayEntriesProvider);
      if (mounted) context.pop();
    } on AppFailure catch (error) {
      if (error.kind == FailureKind.conflict) await _loadLatest();
      if (error.kind != FailureKind.network) {
        ref.invalidate(dayEntriesProvider);
      }
      if (mounted) setState(() => failure = error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<api.ActivityResponse?> _find(String id) async {
    final today = dayOf(ref.read(clockProvider)());
    final entries = await repository.list(
      today.subtract(const Duration(days: editWindowDays)),
      today.add(const Duration(days: 1)),
    );
    for (final candidate in entries) {
      if (candidate.id == id) return candidate;
    }
    return null;
  }

  Future<void> _loadLatest() async {
    try {
      final latest = await _find(entry!.id);
      if (latest != null && mounted) setState(() => fill(latest));
    } on AppFailure {
      // Keep the form; the original failure is more useful.
    }
  }

  Future<void> _openExisting(String id) async {
    setState(() => busy = true);
    try {
      final existing = await _find(id);
      if (!mounted) return;
      setState(() {
        if (existing == null) {
          failure = const AppFailure(FailureKind.notFound);
        } else {
          fill(existing);
          failure = null;
          _attempt = null;
        }
      });
    } on AppFailure catch (error) {
      if (mounted) setState(() => failure = error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// The failure, with a way to the entry that would be counted twice.
  List<Widget> failureWidgets() {
    final current = failure;
    if (current == null) return const [];
    final existingId = current.existingActivityId;
    return [
      ErrorBanner(current),
      if (existingId != null)
        TextButton(
          onPressed: busy ? null : () => _openExisting(existingId),
          child: Text(AppLocalizations.of(context).openExisting),
        ),
      const SizedBox(height: 16),
    ];
  }

  /// The stored result and its source, then Save and Delete.
  List<Widget> resultAndActions(VoidCallback save) {
    final l10n = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final factor = entry?.result.factor;
    return [
      if (entry != null) ...[
        const SizedBox(height: 8),
        Text(resultText(context, entry!.result)),
        if (factor != null) ...[
          Text(
            l10n.resultSource(
              factor.source_,
              factor.geography,
              '${factor.referenceYear}',
            ),
            style: small,
          ),
          Text(factor.limitations, style: small),
        ],
      ],
      const SizedBox(height: 16),
      FilledButton(
        onPressed: busy ? null : save,
        child: busy
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(l10n.save),
      ),
      if (entry != null)
        TextButton(
          onPressed: busy ? null : deleteEntry,
          child: Text(
            l10n.deleteEntry,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
    ];
  }

  Widget dayTile() => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(AppLocalizations.of(context).foodDate),
    subtitle: Text(dayText(context, day)),
    trailing: const Icon(Icons.calendar_today_outlined),
    onTap: busy ? null : pickDay,
  );
}
