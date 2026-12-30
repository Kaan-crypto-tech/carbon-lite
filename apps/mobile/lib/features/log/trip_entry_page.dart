import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/failure_text.dart';
import '../../core/failure.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_widgets.dart';
import '../survey/survey_providers.dart';
import 'airport_picker_page.dart';
import 'day_widgets.dart';
import 'entry_editing.dart';
import 'entry_template.dart';
import 'log_providers.dart';
import 'log_rules.dart';
import 'log_text.dart';
import 'pending_queue.dart';

/// Adds a trip, or corrects or deletes [entry] (METHODOLOGY.md, section 5).
class TripEntryPage extends ConsumerStatefulWidget {
  const TripEntryPage({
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
  ConsumerState<TripEntryPage> createState() => _TripEntryPageState();
}

class _TripEntryPageState extends ConsumerState<TripEntryPage>
    with EntryEditing {
  final _distance = TextEditingController();
  final _consumption = TextEditingController();
  String? _modeKey;
  String? _fuelKey;
  int? _occupants;
  api.Airport? _origin;
  api.Airport? _destination;
  String? _cabinKey;
  api.AlternativeResponse? _alternative;

  /// The car a stored comparison was made with.
  api.AlternativeResponse? _storedCar;
  bool _consumptionUnknown = false;
  bool _approximate = false;
  bool _fromSurvey = false;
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
    _distance.dispose();
    _consumption.dispose();
    super.dispose();
  }

  @override
  bool get templateOnly => widget.templateOnly;

  @override
  void apply(EntryTemplate template) {
    final trip = template.transport!;
    _modeKey = trip.mode;
    _fuelKey = trip.fuel;
    _occupants = trip.occupants;
    _distance.text = trip.flight != null || trip.distanceKm == null
        ? ''
        : numberInput(trip.distanceKm!);
    _consumption.text = trip.consumption == null
        ? ''
        : numberInput(trip.consumption!);
    _consumptionUnknown = trip.mode == 'car' && trip.consumption == null;
    _approximate = template.provenance == api.EntryProvenance.approximate;
    _fromSurvey = false;
    _origin = trip.flight?.origin;
    _destination = trip.flight?.destination;
    _cabinKey = trip.flight?.cabin;
    _alternative = trip.insteadOf;
    if (trip.insteadOf?.fuel != null) _storedCar = trip.insteadOf;
  }

  /// Asked for walking and cycling. A car is offered only if one is known:
  /// the stored one, or the one described in the survey.
  api.AlternativeResponse? _alternativeCar() {
    if (_storedCar != null) return _storedCar;
    final car = surveyCar(ref.read(surveyStatusProvider).value?.current);
    return car.fuel == null
        ? null
        : api.AlternativeResponse(
            mode: 'car',
            fuel: car.fuel,
            consumption: car.consumption,
          );
  }

  bool get _domestic =>
      _origin != null && _origin!.countryCode == _destination?.countryCode;

  Future<void> _chooseAirport({required bool origin}) async {
    final airport = await Navigator.of(context).push<api.Airport>(
      MaterialPageRoute(builder: (_) => const AirportPickerPage()),
    );
    if (airport == null || !mounted) return;
    setState(() => origin ? _origin = airport : _destination = airport);
  }

  void _chooseMode(api.TransportMode mode) => setState(() {
    _modeKey = mode.key;
    _fromSurvey = false;
    if (mode.kind != api.TransportKind.active) _alternative = null;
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

  Future<void> _saveFlight(api.TransportMode mode, api.CabinClass? cabin) {
    final (origin, destination) = (_origin, _destination);
    if (origin == null ||
        destination == null ||
        origin.iata == destination.iata ||
        cabin == null) {
      setState(() => _showErrors = true);
      return Future.value();
    }
    return saveEntry(
      EntryTemplate(
        provenance: api.EntryProvenance.userReported,
        transport: api.RoutineTransport(
          mode: mode.key,
          distanceKm: null,
          fuel: null,
          consumption: null,
          occupants: null,
          flight: api.FlightResponse(
            origin: origin,
            destination: destination,
            cabin: cabin.key,
          ),
          insteadOf: null,
        ),
      ),
      content: [mode.key, origin.iata, destination.iata, cabin.key],
    );
  }

  Future<void> _save(
    api.TransportMode? mode,
    api.CarFuel? fuel,
    api.CabinClass? cabin,
  ) async {
    if (mode?.kind == api.TransportKind.flight) {
      return _saveFlight(mode!, cabin);
    }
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
      EntryTemplate(
        provenance: _approximate
            ? api.EntryProvenance.approximate
            : api.EntryProvenance.userReported,
        transport: api.RoutineTransport(
          mode: mode.key,
          distanceKm: distance,
          fuel: isCar ? fuel!.key : null,
          consumption: isCar ? consumption : null,
          occupants: occupants,
          flight: null,
          insteadOf: _alternative,
        ),
      ),
      content: [
        mode.key,
        distance,
        fuel?.key,
        consumption,
        occupants,
        _alternative?.toJson(),
      ],
    );
  }

  String _modeName(String key) {
    final names = modeNames(ref.read(transportCatalogProvider).value);
    return names[key] == null ? key : nameText(context, names[key]!);
  }

  @override
  List<Widget> belowResult() {
    final comparison = entry?.comparison;
    if (comparison == null) return const [];
    final l10n = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final kg = comparison.kgCo2e;
    final factor = comparison.factor;
    return [
      const SizedBox(height: 8),
      Text(
        l10n.comparisonShort(
          _modeName(entry!.transport!.insteadOf!.mode),
          kg != null
              ? kgText(context, kg)
              : reasonText(l10n, comparison.reason),
        ),
      ),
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
      Text(l10n.comparisonNote, style: small),
    ];
  }

  List<Widget> _flightFields(
    AppLocalizations l10n,
    List<api.CabinClass> cabins,
    api.CabinClass? cabin,
  ) {
    final error = TextStyle(color: Theme.of(context).colorScheme.error);
    Widget tile(String label, api.Airport? airport, {required bool origin}) =>
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          subtitle: Text(
            airport == null ? l10n.flightChooseAirport : airportText(airport),
            style: _showErrors && airport == null ? error : null,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: busy ? null : () => _chooseAirport(origin: origin),
        );
    return [
      tile(l10n.flightFrom, _origin, origin: true),
      tile(l10n.flightTo, _destination, origin: false),
      if (_origin != null && _origin!.iata == _destination?.iata)
        Text(l10n.flightSameAirport, style: error),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(
        // Another route may offer other classes.
        key: ValueKey('cabin-${entry?.revision}-$_domestic-${cabin?.key}'),
        initialValue: cabin?.key,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: l10n.flightCabin,
          errorText: _showErrors && cabin == null
              ? l10n.flightCabinChoose
              : null,
        ),
        items: [
          for (final option in cabins)
            DropdownMenuItem(
              value: option.key,
              child: Text(nameText(context, option.name)),
            ),
        ],
        onChanged: busy ? null : (key) => setState(() => _cabinKey = key),
      ),
      const SizedBox(height: 8),
      Text(l10n.flightNote, style: Theme.of(context).textTheme.bodySmall),
    ];
  }

  List<Widget> _activeFields(
    AppLocalizations l10n,
    List<api.TransportMode> modes,
  ) {
    final car = _alternativeCar();
    return [
      Text(l10n.tripActive),
      const SizedBox(height: 16),
      DropdownButtonFormField<String>(
        key: ValueKey('instead-${entry?.revision}'),
        initialValue: _alternative?.mode ?? '',
        isExpanded: true,
        decoration: InputDecoration(
          labelText: l10n.comparisonField,
          helperText: _alternative?.mode == 'car'
              ? l10n.comparisonCar
              : l10n.comparisonHelp,
          helperMaxLines: 4,
        ),
        items: [
          DropdownMenuItem(value: '', child: Text(l10n.comparisonNone)),
          for (final option in modes)
            if (option.comparable &&
                (option.kind != api.TransportKind.car || car != null))
              DropdownMenuItem(
                value: option.key,
                child: Text(nameText(context, option.name)),
              ),
        ],
        onChanged: busy
            ? null
            : (key) => setState(
                () => _alternative = key == null || key.isEmpty
                    ? null
                    : key == 'car'
                    ? car
                    : api.AlternativeResponse(
                        mode: key,
                        fuel: null,
                        consumption: null,
                      ),
              ),
      ),
    ];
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
    final isFlight = mode?.kind == api.TransportKind.flight;
    final allCabins = catalog.value?.cabins ?? <api.CabinClass>[];
    final cabins = [
      for (final option in allCabins)
        if (option.domestic || !_domestic) option,
    ];
    api.CabinClass? cabin;
    for (final candidate in cabins) {
      if (candidate.key == _cabinKey) cabin = candidate;
    }
    final error = Theme.of(context).colorScheme.error;
    if (isReadOnly) {
      final stored = entry!.transport!;
      return readOnlyPage([
        (
          l10n.tripMode,
          mode == null ? stored.mode : nameText(context, mode.name),
        ),
        if (stored.flight != null) ...[
          (l10n.flightFrom, airportText(stored.flight!.origin)),
          (l10n.flightTo, airportText(stored.flight!.destination)),
          (
            l10n.flightCabin,
            cabin == null
                ? stored.flight!.cabin
                : nameText(context, cabin.name),
          ),
        ],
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
          if (!templateOnly) dayTile(),
          if (isFlight)
            ..._flightFields(l10n, cabins, cabin)
          else ...[
            TextField(
              controller: _distance,
              enabled: !busy,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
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
          ],
          if (mode?.kind == api.TransportKind.active)
            ..._activeFields(l10n, modes),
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
          ...resultAndActions(() => _save(mode, fuel, cabin)),
        ],
      ],
    );
  }
}
