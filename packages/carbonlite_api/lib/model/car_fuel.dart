//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CarFuel {
  /// Returns a new [CarFuel] instance.
  CarFuel({
    required this.calculable,
    required this.consumptionUnit,
    required this.key,
    required this.name,
  });

  bool calculable;

  ConsumptionUnit consumptionUnit;

  String key;

  LocalizedName name;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CarFuel &&
    other.calculable == calculable &&
    other.consumptionUnit == consumptionUnit &&
    other.key == key &&
    other.name == name;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (calculable.hashCode) +
    (consumptionUnit.hashCode) +
    (key.hashCode) +
    (name.hashCode);

  @override
  String toString() => 'CarFuel[calculable=$calculable, consumptionUnit=$consumptionUnit, key=$key, name=$name]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'calculable'] = this.calculable;
      json[r'consumption_unit'] = this.consumptionUnit;
      json[r'key'] = this.key;
      json[r'name'] = this.name;
    return json;
  }

  /// Returns a new [CarFuel] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CarFuel? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'calculable'), 'Required key "CarFuel[calculable]" is missing from JSON.');
        assert(json[r'calculable'] != null, 'Required key "CarFuel[calculable]" has a null value in JSON.');
        assert(json.containsKey(r'consumption_unit'), 'Required key "CarFuel[consumption_unit]" is missing from JSON.');
        assert(json[r'consumption_unit'] != null, 'Required key "CarFuel[consumption_unit]" has a null value in JSON.');
        assert(json.containsKey(r'key'), 'Required key "CarFuel[key]" is missing from JSON.');
        assert(json[r'key'] != null, 'Required key "CarFuel[key]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "CarFuel[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "CarFuel[name]" has a null value in JSON.');
        return true;
      }());

      return CarFuel(
        calculable: mapValueOfType<bool>(json, r'calculable')!,
        consumptionUnit: ConsumptionUnit.fromJson(json[r'consumption_unit'])!,
        key: mapValueOfType<String>(json, r'key')!,
        name: LocalizedName.fromJson(json[r'name'])!,
      );
    }
    return null;
  }

  static List<CarFuel> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CarFuel>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CarFuel.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CarFuel> mapFromJson(dynamic json) {
    final map = <String, CarFuel>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CarFuel.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CarFuel-objects as value to a dart map
  static Map<String, List<CarFuel>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CarFuel>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CarFuel.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'calculable',
    'consumption_unit',
    'key',
    'name',
  };
}

