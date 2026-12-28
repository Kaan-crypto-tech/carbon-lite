import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/api/consumption_repository.dart';
import '../../core/failure.dart';
import '../../core/profile_controller.dart';
import '../../core/providers.dart';
import '../../core/uuid.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_widgets.dart';
import '../onboarding/timezone_providers.dart';
import 'food_picker_page.dart';
import 'log_providers.dart';
import 'log_rules.dart';
import 'log_text.dart';

/// Adds a food entry, or corrects or deletes [entry].
class FoodEntryPage extends ConsumerStatefulWidget {
  const FoodEntryPage({this.entry, super.key});

  final api.ActivityResponse? entry;

  @override
  ConsumerState<FoodEntryPage> createState() => _FoodEntryPageState();
}

class _FoodEntryPageState extends ConsumerState<FoodEntryPage> {
  final _amount = TextEditingController();
  final _newId = newUuid();
  late api.ActivityResponse? _entry = widget.entry;
  late DateTime _day;
  String? _foodKey;
  api.Meal? _meal;
  api.FoodUnit _unit = api.FoodUnit.g;
  bool _approximate = false;

  bool _busy = false;
  bool _showErrors = false;
  AppFailure? _failure;

  /// The last request. Sending the same content again repeats its operation
  /// ID, so a lost answer never leads to a second entry.
  ({String content, String operationId})? _attempt;

  @override
  void initState() {
    super.initState();
    _day = ref.read(selectedDayProvider);
    if (_entry != null) _fill(_entry!);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _fill(api.ActivityResponse entry) {
    _entry = entry;
    _day = dayOf(entry.localDate);
    _foodKey = entry.food.foodKey;
    _meal = entry.food.meal;
    _unit = entry.food.unit;
    _approximate = entry.provenance == api.EntryProvenance.approximate;
    final amount = entry.food.amount;
    _amount.text = amount == amount.roundToDouble()
        ? '${amount.round()}'
        : '$amount';
  }

  ConsumptionRepository get _repository =>
      ref.read(consumptionRepositoryProvider);

  Future<void> _choose(List<api.FoodGroup> groups) async {
    final food = await Navigator.of(context).push<api.Food>(
      MaterialPageRoute(builder: (_) => FoodPickerPage(groups: groups)),
    );
    if (food == null || !mounted) return;
    setState(() {
      _foodKey = food.key;
      if (food.portionMassG == null) _unit = api.FoodUnit.g;
    });
  }

  Future<void> _pickDay() async {
    final today = dayOf(ref.read(clockProvider)());
    final first = today.subtract(const Duration(days: editWindowDays));
    final picked = await showDatePicker(
      context: context,
      initialDate: _day.isBefore(first) ? first : _day,
      firstDate: first,
      lastDate: today,
    );
    if (picked != null && mounted) setState(() => _day = dayOf(picked));
  }

  Future<bool> _confirm(String title, String body, String action) async {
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

  Future<String> _timezone() async {
    try {
      return await ref.read(deviceTimezoneProvider.future);
    } on Object {
      final profile = ref.read(profileControllerProvider).value?.profile;
      if (profile?.timezone == null) throw AppFailure.unknown;
      return profile!.timezone!;
    }
  }

  Future<void> _save() async {
    final amount = parseAmount(_amount.text, _unit);
    final foodKey = _foodKey;
    final meal = _meal;
    if (amount == null || foodKey == null || meal == null) {
      setState(() => _showErrors = true);
      return;
    }
    if (isUnusual(amount, _unit)) {
      final l10n = AppLocalizations.of(context);
      final sure = await _confirm(
        l10n.amountUnusualTitle,
        l10n.amountUnusualBody(amountText(context, amount, _unit)),
        l10n.amountUnusualConfirm,
      );
      if (!sure || !mounted) return;
    }
    await _run(() async {
      final timezone = await _timezone();
      final provenance = _approximate
          ? api.EntryProvenance.approximate
          : api.EntryProvenance.userReported;
      final food = api.FoodEntry(
        foodKey: foodKey,
        meal: meal,
        amount: amount,
        unit: _unit,
      );
      final current = _entry;
      final content = [
        current?.revision,
        _day,
        timezone,
        provenance,
        foodKey,
        meal,
        amount,
        _unit,
      ].join('|');
      if (_attempt?.content != content) {
        _attempt = (content: content, operationId: newUuid());
      }
      final operationId = _attempt!.operationId;
      if (current == null) {
        await _repository.create(
          api.ActivityCreate(
            id: _newId,
            operationId: operationId,
            category: api.ActivityCreateCategoryEnum.food,
            localDate: _day,
            timezone: timezone,
            provenance: provenance,
            food: food,
          ),
        );
      } else {
        await _repository.update(
          current.id,
          api.ActivityUpdate(
            operationId: operationId,
            expectedRevision: current.revision,
            localDate: _day,
            timezone: timezone,
            provenance: provenance,
            food: food,
          ),
        );
      }
      // Show the day the entry went to.
      ref.read(selectedDayProvider.notifier).select(_day);
    });
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final sure = await _confirm(
      l10n.deleteEntry,
      l10n.deleteEntryBody,
      l10n.delete,
    );
    if (!sure || !mounted) return;
    final current = _entry!;
    await _run(() {
      final content = 'delete|${current.revision}';
      if (_attempt?.content != content) {
        _attempt = (content: content, operationId: newUuid());
      }
      return _repository.delete(
        current.id,
        operationId: _attempt!.operationId,
        expectedRevision: current.revision,
      );
    });
  }

  /// Runs a change and closes the page. On failure the form stays as it is.
  Future<void> _run(Future<void> Function() change) async {
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      await change();
      ref.invalidate(dayEntriesProvider);
      if (mounted) context.pop();
    } on AppFailure catch (failure) {
      if (failure.kind == FailureKind.conflict) await _loadLatest();
      if (failure.kind != FailureKind.network) {
        ref.invalidate(dayEntriesProvider);
      }
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<api.ActivityResponse?> _find(String id) async {
    final today = dayOf(ref.read(clockProvider)());
    final entries = await _repository.list(
      today.subtract(const Duration(days: editWindowDays)),
      today.add(const Duration(days: 1)),
    );
    for (final entry in entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  Future<void> _loadLatest() async {
    try {
      final latest = await _find(_entry!.id);
      if (latest != null && mounted) setState(() => _fill(latest));
    } on AppFailure {
      // Keep the form; the original failure is more useful.
    }
  }

  Future<void> _openExisting(String id) async {
    setState(() => _busy = true);
    try {
      final existing = await _find(id);
      if (!mounted) return;
      if (existing == null) {
        setState(() => _failure = const AppFailure(FailureKind.notFound));
      } else {
        setState(() {
          _fill(existing);
          _failure = null;
          _attempt = null;
        });
      }
    } on AppFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Keeps the chosen day while this page covers the Log tab.
    ref.watch(selectedDayProvider);
    final catalog = ref.watch(foodCatalogProvider);
    final groups = catalog.value?.groups;
    api.Food? food;
    for (final group in groups ?? <api.FoodGroup>[]) {
      for (final candidate in group.foods) {
        if (candidate.key == _foodKey) food = candidate;
      }
    }
    final existingId = _failure?.existingActivityId;
    final factor = _entry?.result.factor;
    return AuthPage(
      title: _entry == null ? l10n.foodNewTitle : l10n.foodEditTitle,
      children: [
        if (_failure != null) ...[
          ErrorBanner(_failure!),
          if (existingId != null)
            TextButton(
              onPressed: _busy ? null : () => _openExisting(existingId),
              child: Text(l10n.openExisting),
            ),
          const SizedBox(height: 16),
        ],
        if (catalog.hasError) ...[
          ErrorBanner(
            catalog.error is AppFailure
                ? catalog.error! as AppFailure
                : AppFailure.unknown,
          ),
          OutlinedButton(
            onPressed: () => ref.invalidate(foodCatalogProvider),
            child: Text(l10n.retry),
          ),
        ] else if (groups == null)
          const Center(child: CircularProgressIndicator())
        else ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.foodField),
            subtitle: Text(
              food == null ? l10n.foodChoose : nameText(context, food.name),
              style: _showErrors && food == null
                  ? TextStyle(color: Theme.of(context).colorScheme.error)
                  : null,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: _busy ? null : () => _choose(groups),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.foodDate),
            subtitle: Text(DateFormat.yMMMEd(localeName(context)).format(_day)),
            trailing: const Icon(Icons.calendar_today_outlined),
            onTap: _busy ? null : _pickDay,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<api.Meal>(
            key: ValueKey('meal-${_entry?.id}-${_entry?.revision}'),
            initialValue: _meal,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.mealField,
              errorText: _showErrors && _meal == null ? l10n.mealChoose : null,
            ),
            items: [
              for (final meal in api.Meal.values)
                DropdownMenuItem(
                  value: meal,
                  child: Text(mealText(l10n, meal)),
                ),
            ],
            onChanged: _busy ? null : (meal) => setState(() => _meal = meal),
          ),
          const SizedBox(height: 16),
          if (food?.portionMassG != null)
            SegmentedButton<api.FoodUnit>(
              segments: [
                ButtonSegment(
                  value: api.FoodUnit.g,
                  label: Text(l10n.unitGrams),
                ),
                ButtonSegment(
                  value: api.FoodUnit.portion,
                  label: Text(l10n.unitPortions),
                ),
              ],
              selected: {_unit},
              onSelectionChanged: _busy
                  ? null
                  : (units) => setState(() {
                      _unit = units.first;
                      // A standard portion is only close to what was eaten.
                      _approximate = _unit == api.FoodUnit.portion;
                    }),
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _amount,
            enabled: !_busy,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText:
                  '${l10n.amountField} (${_unit == api.FoodUnit.portion ? l10n.unitPortions : l10n.unitGrams})',
              helperText: food == null
                  ? null
                  : _unit == api.FoodUnit.portion
                  ? l10n.portionMass(numberText(context, food.portionMassG!))
                  : basisText(l10n, food.basis),
              helperMaxLines: 4,
              errorText: _showErrors && parseAmount(_amount.text, _unit) == null
                  ? l10n.amountInvalid(
                      numberText(context, maximumAmount(_unit)),
                    )
                  : null,
              errorMaxLines: 4,
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (food != null && food.portionMassG == null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l10n.gramsOnly),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.amountApproximate),
            value: _approximate,
            onChanged: _busy
                ? null
                : (value) => setState(() => _approximate = value),
          ),
          if (_entry != null) ...[
            const SizedBox(height: 8),
            Text(resultText(context, _entry!.result)),
            if (factor != null) ...[
              Text(
                l10n.resultSource(
                  factor.source_,
                  factor.geography,
                  '${factor.referenceYear}',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                factor.limitations,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
          const SizedBox(height: 16),
          BusyButton(label: l10n.save, busy: _busy, onPressed: _save),
          if (_entry != null)
            TextButton(
              onPressed: _busy ? null : _delete,
              child: Text(
                l10n.deleteEntry,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ],
    );
  }
}
