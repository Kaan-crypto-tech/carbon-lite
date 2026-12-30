//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class TransportEntry {
  /// Returns a new [TransportEntry] instance.
  TransportEntry({
    this.consumption,
    this.distanceKm,
    this.flight,
    this.fuel,
    this.insteadOf,
    required this.mode,
    this.occupants,
  });

  /// Cars only, per 100 km in the fuel's unit. Null: not known.
  ///
  /// Minimum value: 0.0
  /// Maximum value: 60.0
  num? consumption;

  /// Kilometres, at most two decimals.
  ///
  /// Minimum value: 0.0
  /// Maximum value: 5000.0
  num? distanceKm;

  /// Flights only.
  FlightEntry? flight;

  /// Cars only.
  String? fuel;

  /// Walking and cycling only, for the comparison.
  Alternative? insteadOf;

  String mode;

  /// People in the car or on the motorcycle.
  ///
  /// Minimum value: 1
  /// Maximum value: 9
  int? occupants;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TransportEntry &&
    other.consumption == consumption &&
    other.distanceKm == distanceKm &&
    other.flight == flight &&
    other.fuel == fuel &&
    other.insteadOf == insteadOf &&
    other.mode == mode &&
    other.occupants == occupants;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (consumption == null ? 0 : consumption!.hashCode) +
    (distanceKm == null ? 0 : distanceKm!.hashCode) +
    (flight == null ? 0 : flight!.hashCode) +
    (fuel == null ? 0 : fuel!.hashCode) +
    (insteadOf == null ? 0 : insteadOf!.hashCode) +
    (mode.hashCode) +
    (occupants == null ? 0 : occupants!.hashCode);

  @override
  String toString() => 'TransportEntry[consumption=$consumption, distanceKm=$distanceKm, flight=$flight, fuel=$fuel, insteadOf=$insteadOf, mode=$mode, occupants=$occupants]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.consumption != null) {
      json[r'consumption'] = this.consumption;
    } else {
      json[r'consumption'] = null;
    }
    if (this.distanceKm != null) {
      json[r'distance_km'] = this.distanceKm;
    } else {
      json[r'distance_km'] = null;
    }
    if (this.flight != null) {
      json[r'flight'] = this.flight;
    } else {
      json[r'flight'] = null;
    }
    if (this.fuel != null) {
      json[r'fuel'] = this.fuel;
    } else {
      json[r'fuel'] = null;
    }
    if (this.insteadOf != null) {
      json[r'instead_of'] = this.insteadOf;
    } else {
      json[r'instead_of'] = null;
    }
      json[r'mode'] = this.mode;
    if (this.occupants != null) {
      json[r'occupants'] = this.occupants;
    } else {
      json[r'occupants'] = null;
    }
    return json;
  }

  /// Returns a new [TransportEntry] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TransportEntry? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'mode'), 'Required key "TransportEntry[mode]" is missing from JSON.');
        assert(json[r'mode'] != null, 'Required key "TransportEntry[mode]" has a null value in JSON.');
        return true;
      }());

      return TransportEntry(
        consumption: json[r'consumption'] == null
            ? null
            : num.parse('${json[r'consumption']}'),
        distanceKm: json[r'distance_km'] == null
            ? null
            : num.parse('${json[r'distance_km']}'),
        flight: FlightEntry.fromJson(json[r'flight']),
        fuel: mapValueOfType<String>(json, r'fuel'),
        insteadOf: Alternative.fromJson(json[r'instead_of']),
        mode: mapValueOfType<String>(json, r'mode')!,
        occupants: mapValueOfType<int>(json, r'occupants'),
      );
    }
    return null;
  }

  static List<TransportEntry> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TransportEntry>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TransportEntry.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TransportEntry> mapFromJson(dynamic json) {
    final map = <String, TransportEntry>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TransportEntry.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TransportEntry-objects as value to a dart map
  static Map<String, List<TransportEntry>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TransportEntry>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TransportEntry.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'mode',
  };
}

