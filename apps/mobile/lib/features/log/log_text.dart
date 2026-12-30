import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

String localeName(BuildContext context) =>
    Localizations.localeOf(context).toString();

String nameText(BuildContext context, api.LocalizedName name) =>
    Localizations.localeOf(context).languageCode == 'tr' ? name.tr : name.en;

String numberText(BuildContext context, num value, {int decimals = 2}) =>
    (NumberFormat.decimalPattern(
      localeName(context),
    )..maximumFractionDigits = decimals).format(value);

String mealText(AppLocalizations l10n, api.Meal meal) => switch (meal) {
  api.Meal.breakfast => l10n.mealBreakfast,
  api.Meal.lunch => l10n.mealLunch,
  api.Meal.dinner => l10n.mealDinner,
  api.Meal.snack => l10n.mealSnack,
  api.Meal.wholeDay => l10n.mealWholeDay,
};

String amountText(BuildContext context, num amount, api.FoodUnit unit) {
  final l10n = AppLocalizations.of(context);
  final number = numberText(context, amount);
  return unit == api.FoodUnit.portion
      ? l10n.amountPortions(amount, number)
      : l10n.amountGrams(number);
}

String basisText(AppLocalizations l10n, api.FoodBasis basis) => switch (basis) {
  api.FoodBasis.raw => l10n.basisRaw,
  api.FoodBasis.cooked => l10n.basisCooked,
  api.FoodBasis.asSold => l10n.basisAsSold,
};

/// Says why there is no number, instead of showing zero (REQ-CALC-010).
String resultText(BuildContext context, api.EstimatedResult result) {
  final l10n = AppLocalizations.of(context);
  final kg = result.kgCo2e;
  if (result.method == api.CalculationMethod.noOperationalEmissions) {
    return l10n.resultNoOperationalEmissions;
  }
  return kg != null ? kgText(context, kg) : reasonText(l10n, result.reason);
}

String kgText(BuildContext context, num kg) {
  // Two significant digits: more would suggest a precision we do not have.
  final decimals = kg >= 10 ? 0 : (kg >= 1 ? 1 : (kg >= 0.1 ? 2 : 3));
  return AppLocalizations.of(context)
      .resultEstimate(numberText(context, kg, decimals: decimals));
}

String reasonText(AppLocalizations l10n, api.UncomputableReason? reason) {
  return switch (reason) {
    api.UncomputableReason.unspecifiedFood => l10n.resultUnspecified,
    api.UncomputableReason.unapprovedPortion => l10n.resultUnapprovedPortion,
    api.UncomputableReason.unsupportedMode => l10n.resultUnsupportedMode,
    api.UncomputableReason.missingFuelConsumption =>
      l10n.resultMissingConsumption,
    api.UncomputableReason.missingChargingEfficiency =>
      l10n.resultMissingChargingEfficiency,
    api.UncomputableReason.missingFactor || null => l10n.resultMissingFactor,
  };
}

/// A stored number as the user would type it again.
String numberInput(num value) =>
    value == value.roundToDouble() ? '${value.round()}' : '$value';

String dayText(BuildContext context, DateTime day) =>
    DateFormat.yMMMEd(localeName(context)).format(day);

/// "Ankara (ESB)", or the airport's name if no city is recorded.
String airportText(api.Airport airport) =>
    '${airport.city ?? airport.name} (${airport.iata})';

/// "IST → ESB · 381 km" for a flight, otherwise the distance alone.
String tripText(BuildContext context, api.TransportEntryResponse trip) {
  final distance = distanceText(context, trip.distanceKm);
  final flight = trip.flight;
  return flight == null
      ? distance
      : AppLocalizations.of(context).entrySummary(
          '${flight.origin.iata} → ${flight.destination.iata}',
          distance,
        );
}

String distanceText(BuildContext context, num km) =>
    AppLocalizations.of(context).distanceKm(numberText(context, km));
