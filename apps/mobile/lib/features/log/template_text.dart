import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import 'entry_template.dart';
import 'log_text.dart';

/// "Apple · 200 g · Lunch" or "City bus · 12 km".
String templateText(
  BuildContext context,
  EntryTemplate template, {
  required Map<String, api.LocalizedName> foods,
  required Map<String, api.LocalizedName> modes,
}) {
  final food = template.food;
  final trip = template.transport;
  String name(Map<String, api.LocalizedName> names, String key) =>
      names[key] == null ? key : nameText(context, names[key]!);
  if (food != null) {
    return [
      name(foods, food.foodKey),
      amountText(context, food.amount, food.unit),
      mealText(AppLocalizations.of(context), food.meal),
    ].join(' · ');
  }
  final flight = trip!.flight;
  return [
    name(modes, trip.mode),
    if (flight != null) '${flight.origin.iata} → ${flight.destination.iata}',
    if (trip.distanceKm != null) distanceText(context, trip.distanceKm!),
  ].join(' · ');
}
