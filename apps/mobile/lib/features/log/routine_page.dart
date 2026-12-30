import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/uuid.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_widgets.dart';
import 'day_widgets.dart';
import 'entry_template.dart';
import 'food_entry_page.dart';
import 'log_providers.dart';
import 'log_text.dart';
import 'template_text.dart';
import 'trip_entry_page.dart';

/// Names a new favourite, or changes or deletes a stored [routine].
class RoutinePage extends ConsumerStatefulWidget {
  const RoutinePage({this.routine, this.template, super.key})
    : assert((routine == null) != (template == null), 'give exactly one');

  final api.RoutineResponse? routine;
  final EntryTemplate? template;

  @override
  ConsumerState<RoutinePage> createState() => _RoutinePageState();
}

class _RoutinePageState extends ConsumerState<RoutinePage> {
  late api.RoutineResponse? _routine = widget.routine;
  late EntryTemplate _template =
      widget.template ?? EntryTemplate.fromRoutine(widget.routine!);
  late final _name = TextEditingController(text: _routine?.name);
  late Set<int> _days = {...?_routine?.weekdays};
  final _newId = newUuid();
  bool _busy = false;
  bool _showErrors = false;
  AppFailure? _failure;

  /// Repeating the same request repeats its operation ID.
  ({String content, String operationId})? _attempt;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? get _validName {
    final name = _name.text.trim();
    return name.isEmpty || name.length > 60 ? null : name;
  }

  String _operationFor(String content) {
    if (_attempt?.content != content) {
      _attempt = (content: content, operationId: newUuid());
    }
    return _attempt!.operationId;
  }

  Future<void> _editContent() async {
    final food = _template.food != null;
    final changed = await Navigator.of(context).push<EntryTemplate>(
      MaterialPageRoute(
        builder: (_) => food
            ? FoodEntryPage(template: _template, templateOnly: true)
            : TripEntryPage(template: _template, templateOnly: true),
      ),
    );
    if (changed != null && mounted) setState(() => _template = changed);
  }

  Future<void> _save() async {
    final name = _validName;
    if (name == null) {
      setState(() => _showErrors = true);
      return;
    }
    final days = _days.toList()..sort();
    final trip = _template.transportEntry;
    final operationId = _operationFor(
      [
        _routine?.revision,
        name,
        days,
        _template.provenance,
        _template.food?.toJson(),
        trip?.toJson(),
      ].join('|'),
    );
    final repository = ref.read(routineRepositoryProvider);
    final current = _routine;
    await _run(
      () => current == null
          ? repository.create(
              api.RoutineCreate(
                id: _newId,
                operationId: operationId,
                name: name,
                weekdays: days,
                provenance: _template.provenance,
                food: _template.food,
                transport: trip,
              ),
            )
          : repository.update(
              current.id,
              api.RoutineUpdate(
                operationId: operationId,
                expectedRevision: current.revision,
                name: name,
                weekdays: days,
                provenance: _template.provenance,
                food: _template.food,
                transport: trip,
              ),
            ),
    );
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.routineDelete),
        content: Text(l10n.routineDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    final current = _routine!;
    await _run(
      () => ref
          .read(routineRepositoryProvider)
          .delete(
            current.id,
            operationId: _operationFor('delete|${current.revision}'),
            expectedRevision: current.revision,
          ),
    );
  }

  /// Runs a change and closes the page. On failure the form stays as it is.
  Future<void> _run(Future<void> Function() change) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await change();
      ref.invalidate(routinesProvider);
      if (mounted) context.pop();
    } on AppFailure catch (failure) {
      if (failure.kind == FailureKind.conflict) await _loadLatest();
      if (mounted) {
        setState(() => _failure = failure);
        showTopOfPage(context);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loadLatest() async {
    try {
      final stored = await ref.refresh(routinesProvider.future);
      for (final routine in stored) {
        if (routine.id != _routine?.id || !mounted) continue;
        setState(() {
          _routine = routine;
          _template = EntryTemplate.fromRoutine(routine);
          _name.text = routine.name;
          _days = {...routine.weekdays};
        });
      }
    } on AppFailure {
      // Keep the form; the original failure is more useful.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthPage(
      title: _routine == null ? l10n.routineNew : l10n.routineEdit,
      children: [
        if (_failure != null) ...[
          ErrorBanner(_failure!),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: _name,
          enabled: !_busy,
          maxLength: 60,
          decoration: InputDecoration(
            labelText: l10n.routineName,
            errorText: _showErrors && _validName == null
                ? l10n.routineNameInvalid
                : null,
          ),
          onChanged: (_) => setState(() {}),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.routineContent),
          subtitle: Text(
            templateText(
              context,
              _template,
              foods: foodNames(ref.watch(foodCatalogProvider).value),
              modes: modeNames(ref.watch(transportCatalogProvider).value),
            ),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: _busy ? null : _editContent,
        ),
        const SizedBox(height: 8),
        Text(l10n.routineDays, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (var day = 1; day <= 7; day++)
              FilterChip(
                // 1 January 2024 was a Monday.
                label: Text(
                  DateFormat.E(localeName(context))
                      .format(DateTime(2024, 1, day)),
                ),
                selected: _days.contains(day),
                onSelected: _busy
                    ? null
                    : (on) => setState(
                        () => on ? _days.add(day) : _days.remove(day),
                      ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          l10n.routineDaysHelp,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        BusyButton(label: l10n.save, busy: _busy, onPressed: _save),
        if (_routine != null)
          TextButton(
            onPressed: _busy ? null : _delete,
            child: Text(
              l10n.routineDelete,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}
