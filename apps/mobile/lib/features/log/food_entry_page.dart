import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_widgets.dart';
import 'entry_editing.dart';
import 'entry_template.dart';
import 'food_picker_page.dart';
import 'log_providers.dart';
import 'log_rules.dart';
import 'log_text.dart';
import 'pending_queue.dart';

/// Adds a food entry, or corrects or deletes [entry].
class FoodEntryPage extends ConsumerStatefulWidget {
  const FoodEntryPage({
    this.entry,
    this.template,
    this.pending,
    this.templateOnly = false,
    super.key,
  });

  final api.ActivityResponse? entry;

  /// What a new entry starts with.
  final EntryTemplate? template;

  /// An entry that has not reached the server.
  final PendingEntry? pending;

  /// Returns an [EntryTemplate] instead of logging.
  final bool templateOnly;

  @override
  ConsumerState<FoodEntryPage> createState() => _FoodEntryPageState();
}

class _FoodEntryPageState extends ConsumerState<FoodEntryPage>
    with EntryEditing {
  final _amount = TextEditingController();
  String? _foodKey;
  api.Meal? _meal;
  api.FoodUnit _unit = api.FoodUnit.g;
  bool _approximate = false;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    if (widget.entry != null) {
      fill(widget.entry!);
    } else if (widget.pending != null) {
      resume(widget.pending!);
    } else if (widget.template != null) {
      startFrom(widget.template!);
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  bool get templateOnly => widget.templateOnly;

  @override
  void apply(EntryTemplate template) {
    final food = template.food!;
    _foodKey = food.foodKey;
    _meal = food.meal;
    _unit = food.unit;
    _approximate = template.provenance == api.EntryProvenance.approximate;
    _amount.text = numberInput(food.amount);
  }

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
      final sure = await confirm(
        l10n.amountUnusualTitle,
        l10n.amountUnusualBody(amountText(context, amount, _unit)),
        l10n.amountUnusualConfirm,
      );
      if (!sure || !mounted) return;
    }
    await saveEntry(
      EntryTemplate(
        provenance: _approximate
            ? api.EntryProvenance.approximate
            : api.EntryProvenance.userReported,
        food: api.FoodEntry(
          foodKey: foodKey,
          meal: meal,
          amount: amount,
          unit: _unit,
        ),
      ),
      content: [foodKey, meal, amount, _unit],
    );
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
    if (isReadOnly) {
      final stored = entry!.food!;
      return readOnlyPage([
        (
          l10n.foodField,
          food == null ? stored.foodKey : nameText(context, food.name),
        ),
        (l10n.mealField, mealText(l10n, stored.meal)),
        (l10n.amountField, amountText(context, stored.amount, stored.unit)),
      ]);
    }
    return AuthPage(
      title: entry == null ? l10n.foodNewTitle : l10n.foodEditTitle,
      children: [
        ...failureWidgets(),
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
            onTap: busy ? null : () => _choose(groups),
          ),
          if (!templateOnly) dayTile(),
          const SizedBox(height: 8),
          DropdownButtonFormField<api.Meal>(
            key: ValueKey('meal-${entry?.id}-${entry?.revision}'),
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
            onChanged: busy ? null : (meal) => setState(() => _meal = meal),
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
              onSelectionChanged: busy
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
            enabled: !busy,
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
            onChanged: busy
                ? null
                : (value) => setState(() => _approximate = value),
          ),
          ...resultAndActions(_save),
        ],
      ],
    );
  }
}
