import 'package:carbonlite_api/api.dart' as api;

/// What an entry contains, without a day: the content of a form, of a
/// favourite or of an entry to repeat. Exactly one of [food] and [transport].
class EntryTemplate {
  const EntryTemplate({
    required this.provenance,
    this.food,
    this.transport,
    this.routineId,
  });

  factory EntryTemplate.fromEntry(api.ActivityResponse entry) {
    final food = entry.food;
    final trip = entry.transport;
    return EntryTemplate(
      provenance: entry.provenance,
      food: food == null
          ? null
          : api.FoodEntry(
              foodKey: food.foodKey,
              meal: food.meal,
              amount: food.amount,
              unit: food.unit,
            ),
      transport: trip == null
          ? null
          : api.RoutineTransport(
              mode: trip.mode,
              // The server measures a flight again.
              distanceKm: trip.flight == null ? trip.distanceKm : null,
              fuel: trip.fuel,
              consumption: trip.consumption,
              occupants: trip.occupants,
              flight: trip.flight,
              insteadOf: trip.insteadOf,
            ),
    );
  }

  /// With [answers], the new entry counts as this day's answer to the
  /// suggestion, so it is not suggested again.
  factory EntryTemplate.fromRoutine(
    api.RoutineResponse routine, {
    bool answers = false,
  }) => EntryTemplate(
    provenance: routine.provenance,
    food: routine.food,
    transport: routine.transport,
    routineId: answers ? routine.id : null,
  );

  static EntryTemplate? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final provenance = api.EntryProvenance.fromJson(json['provenance']);
    final food = api.FoodEntry.fromJson(json['food']);
    final transport = api.RoutineTransport.fromJson(json['transport']);
    if (provenance == null || (food == null) == (transport == null)) {
      return null;
    }
    return EntryTemplate(
      provenance: provenance,
      food: food,
      transport: transport,
      routineId: json['routine_id'] as String?,
    );
  }

  Map<String, Object?> toJson() => {
    'provenance': provenance,
    'food': food,
    'transport': transport,
    'routine_id': routineId,
  };

  final api.EntryProvenance provenance;
  final api.FoodEntry? food;
  final api.RoutineTransport? transport;
  final String? routineId;

  api.Category get category =>
      food != null ? api.Category.food : api.Category.transport;

  /// The same content, as the answer to a routine's suggestion.
  EntryTemplate answering(String? routineId) => EntryTemplate(
    provenance: provenance,
    food: food,
    transport: transport,
    routineId: routineId,
  );

  /// The form that shows it.
  String get path => food != null ? '/log/food' : '/log/trip';

  /// The trip as the server takes it.
  api.TransportEntry? get transportEntry {
    final trip = transport;
    if (trip == null) return null;
    final flight = trip.flight;
    final other = trip.insteadOf;
    return api.TransportEntry(
      mode: trip.mode,
      distanceKm: trip.distanceKm,
      fuel: trip.fuel,
      consumption: trip.consumption,
      occupants: trip.occupants,
      flight: flight == null
          ? null
          : api.FlightEntry(
              origin: flight.origin.iata,
              destination: flight.destination.iata,
              cabin: flight.cabin,
            ),
      insteadOf: other == null
          ? null
          : api.Alternative(
              mode: other.mode,
              fuel: other.fuel,
              consumption: other.consumption,
            ),
    );
  }
}
