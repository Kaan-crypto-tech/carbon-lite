import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_widgets.dart';
import '../survey/survey_providers.dart';
import 'entry_editing.dart';
import 'log_providers.dart';
import 'log_rules.dart';
import 'log_text.dart';

/// Adds a trip, or corrects or deletes [entry] (METHODOLOGY.md, section 5).
class TripEntryPage extends ConsumerStatefulWidget {
  const TripEntryPage({this.entry, super.key});

  final api.ActivityResponse? entry;

  @override
  ConsumerState<TripEntryPage> createState() => _TripEntryPageState();
}

class _TripEntryPageState extends ConsumerState<TripEntryPage>
    with EntryEditing {
  final _distance = TextEditingController();
  final _consumption = TextEditingController();
  String? _modeKey;
  String? _fuelKey;
  int? _occupants;
  bool _consumptionUnknown = false;
  bool _approximate = false;
  bool _fromSurvey = false;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    if (widget.entry != null) fill(widget.entry!);
  }

  @override
  void dispose() {
    _distance.dispose();
    _consumption.dispose();
    super.dispose();
  }

  @override
  void fill(api.ActivityResponse stored) {
    final trip = stored.transport!;
    entry = stored;
    day = dayOf(stored.localDate);
    _modeKey = trip.mode;
    _fuelKey = trip.fuel;
    _occupants = trip.occupants;
    _distance.text = numberInput(trip.distanceKm);
    _consumption.text = trip.consumption == null
        ? ''
        : numberInput(trip.consumption!);
    _consumptionUnknown = trip.mode == 'car' && trip.consumption == null;
    _approximate = stored.provenance == api.EntryProvenance.approximate;
    _fromSurvey = false;
  }

  void _chooseMode(api.TransportMode mode) => setState(() {
    _modeKey = mode.key;
    _fromSurvey = false;
    if (mode.kind == api.TransportKind.car) {
      // A new car trip starts from the car described in the survey.
      final car = surveyCar(ref.read(surveyStatusProvider).value?.current);
      if (entry == null && _fuelKey == null && car.fuel != null) {
        _fuelKey = car.fuel;
        _occupants = car.occupants ?? 1;
        _consumption.text = car.consumption == null
            ? ''
            : numberInput(car.consumption!);
        _consumptionUnknown = car.consumption == null;
        _fromSurvey = true;
      }
      _occupants ??= 1;
    } else {
      _fuelKey = null;
      _consumption.clear();
      _consumptionUnknown = false;
      _occupants = mode.kind == api.TransportKind.vehicle ? 1 : null;
    }
  });

  Future<void> _save(api.TransportMode? mode, api.CarFuel? fuel) async {
    final distance = parseDistance(_distance.text);
    final isCar = mode?.kind == api.TransportKind.car;
    final consumption = fuel == null || _consumptionUnknown
        ? null
        : parseConsumption(_consumption.text, fuel.consumptionUnit);
    final carIncomplete =
        isCar &&
        (fuel == null || (!_consumptionUnknown && consumption == null));
    if (mode == null || distance == null || carIncomplete) {
      setState(() => _showErrors = true);
      return;
    }
    final occupants = isCar || mode.kind == api.TransportKind.vehicle
        ? _occupants ?? 1
        : null;
    await saveEntry(
      provenance: _approximate
          ? api.EntryProvenance.approximate
          : api.EntryProvenance.userReported,
      transport: api.TransportEntry(
        mode: mode.key,
        distanceKm: distance,
        fuel: isCar ? fuel!.key : null,
        consumption: isCar ? consumption : null,
        occupants: occupants,
      ),
      content: [mode.key, distance, fuel?.key, consumption, occupants],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.watch(selectedDayProvider);
    final catalog = ref.watch(transportCatalogProvider);
    final modes = catalog.value?.modes;
    api.TransportMode? mode;
    for (final candidate in modes ?? <api.TransportMode>[]) {
      if (candidate.key == _modeKey) mode = candidate;
    }
    api.CarFuel? fuel;
    for (final candidate in mode?.fuels ?? <api.CarFuel>[]) {
      if (candidate.key == _fuelKey) fuel = candidate;
    }
    final error = Theme.of(context).colorScheme.error;
    if (isReadOnly) {
      final stored = entry!.transport!;
      return readOnlyPage([
        (
          l10n.tripMode,
          mode == null ? stored.mode : nameText(context, mode.name),
        ),
        (l10n.tripDistance, numberText(context, stored.distanceKm)),
        if (stored.fuel != null) ...[
          (
            l10n.tripFuel,
            fuel == null ? stored.fuel! : nameText(context, fuel.name),
          ),
          (
            stored.fuel == 'electric'
                ? l10n.tripConsumptionKwh
                : l10n.tripConsumptionLitres,
            stored.consumption == null
                ? l10n.tripConsumptionUnknown
                : numberText(context, stored.consumption!),
          ),
        ],
        if (stored.occupants != null)
          (
            stored.fuel == null ? l10n.tripRiders : l10n.tripOccupants,
            '${stored.occupants}',
          ),
      ]);
    }
    return AuthPage(
      title: entry == null ? l10n.tripNewTitle : l10n.tripEditTitle,
      children: [
        ...failureWidgets(),
        if (catalog.hasError) ...[
          ErrorBanner(
            catalog.error is AppFailure
                ? catalog.error! as AppFailure
                : AppFailure.unknown,
          ),
          OutlinedButton(
            onPressed: () => ref.invalidate(transportCatalogProvider),
            child: Text(l10n.retry),
          ),
        ] else if (modes == null)
          const Center(child: CircularProgressIndicator())
        else ...[
          DropdownButtonFormField<String>(
            key: ValueKey('mode-${entry?.id}-${entry?.revision}'),
            initialValue: _modeKey,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.tripMode,
              errorText: _showErrors && mode == null
                  ? l10n.tripModeChoose
                  : null,
            ),
            items: [
              for (final option in modes)
                DropdownMenuItem(
                  value: option.key,
                  child: Text(nameText(context, option.name)),
                ),
            ],
            onChanged: busy
                ? null
                : (key) => _chooseMode(modes.firstWhere((m) => m.key == key)),
          ),
          dayTile(),
          TextField(
            controller: _distance,
            enabled: !busy,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.tripDistance,
              errorText: _showErrors && parseDistance(_distance.text) == null
                  ? l10n.tripDistanceInvalid(
                      numberText(context, maximumDistanceKm),
                    )
                  : null,
              errorMaxLines: 3,
            ),
            onChanged: (_) => setState(() {}),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.tripDistanceApproximate),
            value: _approximate,
            onChanged: busy
                ? null
                : (value) => setState(() => _approximate = value),
          ),
          if (mode?.kind == api.TransportKind.active) Text(l10n.tripActive),
          if (mode?.kind == api.TransportKind.car) ...[
            if (_fromSurvey)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(l10n.tripFromSurvey),
              ),
            DropdownButtonFormField<String>(
              key: ValueKey('fuel-${entry?.revision}-$_fromSurvey'),
              initialValue: _fuelKey,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.tripFuel,
                errorText: _showErrors && fuel == null
                    ? l10n.tripFuelChoose
                    : null,
              ),
              items: [
                for (final option in mode!.fuels ?? <api.CarFuel>[])
                  DropdownMenuItem(
                    value: option.key,
                    child: Text(nameText(context, option.name)),
                  ),
              ],
              onChanged: busy
                  ? null
                  : (key) => setState(() {
                      _fuelKey = key;
                      _consumption.clear();
                    }),
            ),
            if (fuel != null) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _consumption,
                enabled: !busy && !_consumptionUnknown,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText:
                      fuel.consumptionUnit == api.ConsumptionUnit.kWhPer100km
                      ? l10n.tripConsumptionKwh
                      : l10n.tripConsumptionLitres,
                  helperText: l10n.tripConsumptionHelp,
                  helperMaxLines: 3,
                  errorText:
                      _showErrors &&
                          !_consumptionUnknown &&
                          parseConsumption(
                                _consumption.text,
                                fuel.consumptionUnit,
                              ) ==
                              null
                      ? l10n.tripConsumptionInvalid(
                          numberText(
                            context,
                            consumptionRange(fuel.consumptionUnit).min,
                          ),
                          numberText(
                            context,
                            consumptionRange(fuel.consumptionUnit).max,
                          ),
                        )
                      : null,
                  errorMaxLines: 3,
                ),
                onChanged: (_) => setState(() {}),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.tripConsumptionUnknown),
                value: _consumptionUnknown,
                onChanged: busy
                    ? null
                    : (value) =>
                          setState(() => _consumptionUnknown = value ?? false),
              ),
            ],
          ],
          if (mode != null && mode.maxOccupants != null) ...[
            DropdownButtonFormField<int>(
              key: ValueKey('people-${mode.key}-${entry?.revision}'),
              initialValue: _occupants ?? 1,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: mode.kind == api.TransportKind.car
                    ? l10n.tripOccupants
                    : l10n.tripRiders,
                helperText: l10n.tripShared,
                helperMaxLines: 2,
              ),
              items: [
                for (var count = 1; count <= mode.maxOccupants!; count++)
                  DropdownMenuItem(value: count, child: Text('$count')),
              ],
              onChanged: busy
                  ? null
                  : (count) => setState(() => _occupants = count),
            ),
          ],
          if (_showErrors && mode == null)
            Text(l10n.tripModeChoose, style: TextStyle(color: error)),
          ...resultAndActions(() => _save(mode, fuel)),
        ],
      ],
    );
  }
}
