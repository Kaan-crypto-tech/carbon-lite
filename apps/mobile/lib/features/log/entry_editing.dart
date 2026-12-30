import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/api/consumption_repository.dart';
import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/uuid.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_widgets.dart';
import 'entry_template.dart';
import 'log_providers.dart';
import 'log_rules.dart';
import 'log_text.dart';
import 'pending_queue.dart';

/// Saving, retrying, correcting and deleting one entry, shared by the food
/// and trip forms. Each change keeps the form filled when it fails.
mixin EntryEditing<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  /// The stored entry, or null for a new one.
  api.ActivityResponse? entry;

  /// An entry that is still on the phone, or null.
  PendingEntry? pending;
  late DateTime day = ref.read(selectedDayProvider);
  final _newId = newUuid();

  bool busy = false;
  AppFailure? failure;

  /// The last request. Sending the same content again repeats its operation
  /// ID, so a lost answer never leads to a second entry.
  ({String content, String operationId})? _attempt;

  /// The suggestion this new entry answers.
  String? _routineId;

  /// Edits the content of a favourite: Save returns it instead of logging it.
  bool get templateOnly => false;

  /// Puts the content into the form.
  void apply(EntryTemplate template);

  /// Puts a stored entry into the form.
  void fill(api.ActivityResponse stored) {
    entry = stored;
    day = dayOf(stored.localDate);
    apply(EntryTemplate.fromEntry(stored));
  }

  /// Continues an entry that has not reached the server.
  void resume(PendingEntry waiting) {
    pending = waiting;
    day = waiting.day;
    startFrom(waiting.template);
  }

  /// Starts a new entry from a favourite, a routine or an earlier entry.
  void startFrom(EntryTemplate template) {
    _routineId = template.routineId;
    apply(template);
  }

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

  /// Creates the entry or replaces the stored one. [content] must change
  /// whenever the request would.
  Future<void> saveEntry(
    EntryTemplate template, {
    required List<Object?> content,
  }) async {
    if (templateOnly) return context.pop(template);
    await _log(template, content);
  }

  Future<void> _log(EntryTemplate template, List<Object?> content) =>
      run(() async {
        final messenger = ScaffoldMessenger.of(context);
        final kept = AppLocalizations.of(context).pendingKept;
        final timezone = await entryTimezone(ref);
        final current = entry;
        final operationId = _operationFor(
          [
            current?.revision,
            day,
            timezone,
            template.provenance,
            ...content,
          ].join('|'),
        );
        if (current == null) {
          final next = PendingEntry(
            id: pending?.id ?? _newId,
            operationId: operationId,
            day: day,
            timezone: timezone,
            // On another day it no longer answers the routine of its first day.
            template: template.answering(
              pending != null && pending!.day != day ? null : _routineId,
            ),
          );
          final confirmed = await logOrKeep(ref, next);
          if (!confirmed) {
            messenger.showSnackBar(SnackBar(content: Text(kept)));
          }
        } else {
          await repository.update(
            current.id,
            api.ActivityUpdate(
              operationId: operationId,
              expectedRevision: current.revision,
              localDate: day,
              timezone: timezone,
              provenance: template.provenance,
              food: template.food,
              transport: template.transportEntry,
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
    final waiting = pending;
    if (waiting != null) {
      await run(
        () => ref.read(pendingQueueProvider.notifier).remove(waiting.id),
      );
      return;
    }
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
      invalidateDays(ref.invalidate);
      if (mounted) context.pop();
    } on AppFailure catch (error) {
      if (error.kind == FailureKind.conflict) await _loadLatest();
      if (error.kind != FailureKind.network) {
        invalidateDays(ref.invalidate);
      }
      if (mounted) {
        setState(() => failure = error);
        showTopOfPage(context);
      }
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
          // The waiting entry stays in its list; this form left it.
          pending = null;
          failure = null;
          _attempt = null;
        }
      });
      // The title and the content are now those of another entry.
      showTopOfPage(context);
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

  /// Whether the stored entry is too old to correct. It can still be deleted.
  bool get isReadOnly =>
      entry != null &&
      !isEditable(dayOf(entry!.localDate), dayOf(ref.read(clockProvider)()));

  /// An old entry as plain text, with Delete as the only action.
  Widget readOnlyPage(List<(String label, String value)> details) {
    final l10n = AppLocalizations.of(context);
    return AuthPage(
      title: l10n.entryTitle,
      children: [
        ...failureWidgets(),
        Text(l10n.entryReadOnly),
        const SizedBox(height: 8),
        for (final (label, value) in [
          (l10n.foodDate, dayText(context, dayOf(entry!.localDate))),
          ...details,
        ])
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(label),
            subtitle: Text(value),
          ),
        if (entry!.provenance == api.EntryProvenance.approximate)
          Text(l10n.amountApproximate),
        ..._result(),
        const SizedBox(height: 16),
        ..._reuseButtons(),
        _deleteButton(),
      ],
    );
  }

  /// What a form adds below its result, such as a comparison.
  List<Widget> belowResult() => const [];

  /// The stored result and where its factor comes from.
  List<Widget> _result() {
    final small = Theme.of(context).textTheme.bodySmall;
    final factor = entry?.result.factor;
    return [
      if (entry != null) ...[
        const SizedBox(height: 8),
        Text(resultText(context, entry!.result)),
        if (factor != null) ...[
          Text(
            AppLocalizations.of(context).resultSource(
              factor.source_,
              factor.geography,
              '${factor.referenceYear}',
            ),
            style: small,
          ),
          Text(factor.limitations, style: small),
        ],
        ...belowResult(),
      ],
    ];
  }

  Widget _deleteButton() => TextButton(
    onPressed: busy ? null : deleteEntry,
    child: Text(
      AppLocalizations.of(context).deleteEntry,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );

  /// The stored result, then Save and Delete.
  List<Widget> resultAndActions(VoidCallback save) => [
    ..._result(),
    const SizedBox(height: 16),
    BusyButton(
      label: AppLocalizations.of(context).save,
      busy: busy,
      onPressed: save,
    ),
    if (entry != null) ..._reuseButtons(),
    if (entry != null || pending != null) _deleteButton(),
  ];

  /// Repeat starts a new entry; the stored one stays as it is.
  List<Widget> _reuseButtons() {
    final l10n = AppLocalizations.of(context);
    EntryTemplate template() => EntryTemplate.fromEntry(entry!);
    return [
      TextButton.icon(
        onPressed: busy
            ? null
            : () => context.pushReplacement(template().path, extra: template()),
        icon: const Icon(Icons.replay),
        label: Text(l10n.entryRepeat),
      ),
      TextButton.icon(
        onPressed: busy
            ? null
            : () => context.push('/log/routine', extra: template()),
        icon: const Icon(Icons.star_outline),
        label: Text(l10n.routineAdd),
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
