//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class TransportEntryResponse {
  /// Returns a new [TransportEntryResponse] instance.
  TransportEntryResponse({
    required this.consumption,
    required this.distanceKm,
    required this.fuel,
    required this.mode,
    required this.occupants,
  });

  num? consumption;

  num distanceKm;

  String? fuel;

  String mode;

  int? occupants;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TransportEntryResponse &&
    other.consumption == consumption &&
    other.distanceKm == distanceKm &&
    other.fuel == fuel &&
    other.mode == mode &&
    other.occupants == occupants;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (consumption == null ? 0 : consumption!.hashCode) +
    (distanceKm.hashCode) +
    (fuel == null ? 0 : fuel!.hashCode) +
    (mode.hashCode) +
    (occupants == null ? 0 : occupants!.hashCode);

  @override
  String toString() => 'TransportEntryResponse[consumption=$consumption, distanceKm=$distanceKm, fuel=$fuel, mode=$mode, occupants=$occupants]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.consumption != null) {
      json[r'consumption'] = this.consumption;
    } else {
      json[r'consumption'] = null;
    }
      json[r'distance_km'] = this.distanceKm;
    if (this.fuel != null) {
      json[r'fuel'] = this.fuel;
    } else {
      json[r'fuel'] = null;
    }
      json[r'mode'] = this.mode;
    if (this.occupants != null) {
      json[r'occupants'] = this.occupants;
    } else {
      json[r'occupants'] = null;
    }
    return json;
  }

  /// Returns a new [TransportEntryResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TransportEntryResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'consumption'), 'Required key "TransportEntryResponse[consumption]" is missing from JSON.');
        assert(json.containsKey(r'distance_km'), 'Required key "TransportEntryResponse[distance_km]" is missing from JSON.');
        assert(json[r'distance_km'] != null, 'Required key "TransportEntryResponse[distance_km]" has a null value in JSON.');
        assert(json.containsKey(r'fuel'), 'Required key "TransportEntryResponse[fuel]" is missing from JSON.');
        assert(json.containsKey(r'mode'), 'Required key "TransportEntryResponse[mode]" is missing from JSON.');
        assert(json[r'mode'] != null, 'Required key "TransportEntryResponse[mode]" has a null value in JSON.');
        assert(json.containsKey(r'occupants'), 'Required key "TransportEntryResponse[occupants]" is missing from JSON.');
        return true;
      }());

      return TransportEntryResponse(
        consumption: json[r'consumption'] == null
            ? null
            : num.parse('${json[r'consumption']}'),
        distanceKm: num.parse('${json[r'distance_km']}'),
        fuel: mapValueOfType<String>(json, r'fuel'),
        mode: mapValueOfType<String>(json, r'mode')!,
        occupants: mapValueOfType<int>(json, r'occupants'),
      );
    }
    return null;
  }

  static List<TransportEntryResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TransportEntryResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TransportEntryResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TransportEntryResponse> mapFromJson(dynamic json) {
    final map = <String, TransportEntryResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TransportEntryResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TransportEntryResponse-objects as value to a dart map
  static Map<String, List<TransportEntryResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TransportEntryResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TransportEntryResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'consumption',
    'distance_km',
    'fuel',
    'mode',
    'occupants',
  };
}

