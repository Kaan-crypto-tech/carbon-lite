//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class TransportMode {
  /// Returns a new [TransportMode] instance.
  TransportMode({
    required this.calculable,
    required this.comparable,
    this.fuels = const [],
    required this.key,
    required this.kind,
    required this.maxOccupants,
    required this.name,
  });

  /// Whether a result is possible now. A car needs a calculable fuel, a flight a calculable cabin class.
  bool calculable;

  /// Can be named as what a walk or a bicycle trip replaced.
  bool comparable;

  /// Cars only.
  List<CarFuel>? fuels;

  String key;

  TransportKind kind;

  /// Cars and motorcycles: how many people the trip can be shared by.
  int? maxOccupants;

  LocalizedName name;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TransportMode &&
    other.calculable == calculable &&
    other.comparable == comparable &&
    _deepEquality.equals(other.fuels, fuels) &&
    other.key == key &&
    other.kind == kind &&
    other.maxOccupants == maxOccupants &&
    other.name == name;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (calculable.hashCode) +
    (comparable.hashCode) +
    (fuels == null ? 0 : fuels!.hashCode) +
    (key.hashCode) +
    (kind.hashCode) +
    (maxOccupants == null ? 0 : maxOccupants!.hashCode) +
    (name.hashCode);

  @override
  String toString() => 'TransportMode[calculable=$calculable, comparable=$comparable, fuels=$fuels, key=$key, kind=$kind, maxOccupants=$maxOccupants, name=$name]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'calculable'] = this.calculable;
      json[r'comparable'] = this.comparable;
    if (this.fuels != null) {
      json[r'fuels'] = this.fuels;
    } else {
      json[r'fuels'] = null;
    }
      json[r'key'] = this.key;
      json[r'kind'] = this.kind;
    if (this.maxOccupants != null) {
      json[r'max_occupants'] = this.maxOccupants;
    } else {
      json[r'max_occupants'] = null;
    }
      json[r'name'] = this.name;
    return json;
  }

  /// Returns a new [TransportMode] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TransportMode? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'calculable'), 'Required key "TransportMode[calculable]" is missing from JSON.');
        assert(json[r'calculable'] != null, 'Required key "TransportMode[calculable]" has a null value in JSON.');
        assert(json.containsKey(r'comparable'), 'Required key "TransportMode[comparable]" is missing from JSON.');
        assert(json[r'comparable'] != null, 'Required key "TransportMode[comparable]" has a null value in JSON.');
        assert(json.containsKey(r'fuels'), 'Required key "TransportMode[fuels]" is missing from JSON.');
        assert(json.containsKey(r'key'), 'Required key "TransportMode[key]" is missing from JSON.');
        assert(json[r'key'] != null, 'Required key "TransportMode[key]" has a null value in JSON.');
        assert(json.containsKey(r'kind'), 'Required key "TransportMode[kind]" is missing from JSON.');
        assert(json[r'kind'] != null, 'Required key "TransportMode[kind]" has a null value in JSON.');
        assert(json.containsKey(r'max_occupants'), 'Required key "TransportMode[max_occupants]" is missing from JSON.');
        assert(json.containsKey(r'name'), 'Required key "TransportMode[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "TransportMode[name]" has a null value in JSON.');
        return true;
      }());

      return TransportMode(
        calculable: mapValueOfType<bool>(json, r'calculable')!,
        comparable: mapValueOfType<bool>(json, r'comparable')!,
        fuels: CarFuel.listFromJson(json[r'fuels']),
        key: mapValueOfType<String>(json, r'key')!,
        kind: TransportKind.fromJson(json[r'kind'])!,
        maxOccupants: mapValueOfType<int>(json, r'max_occupants'),
        name: LocalizedName.fromJson(json[r'name'])!,
      );
    }
    return null;
  }

  static List<TransportMode> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TransportMode>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TransportMode.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TransportMode> mapFromJson(dynamic json) {
    final map = <String, TransportMode>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TransportMode.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TransportMode-objects as value to a dart map
  static Map<String, List<TransportMode>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TransportMode>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TransportMode.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'calculable',
    'comparable',
    'fuels',
    'key',
    'kind',
    'max_occupants',
    'name',
  };
}

