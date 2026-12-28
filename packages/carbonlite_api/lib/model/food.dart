//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Food {
  /// Returns a new [Food] instance.
  Food({
    required this.basis,
    required this.calculable,
    required this.key,
    required this.name,
    required this.portionMassG,
  });

  FoodBasis basis;

  /// Whether an approved emission factor is in use.
  bool calculable;

  String key;

  LocalizedName name;

  /// Grams in one standard portion. Null: enter grams, no portion is sourced.
  num? portionMassG;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Food &&
    other.basis == basis &&
    other.calculable == calculable &&
    other.key == key &&
    other.name == name &&
    other.portionMassG == portionMassG;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (basis.hashCode) +
    (calculable.hashCode) +
    (key.hashCode) +
    (name.hashCode) +
    (portionMassG == null ? 0 : portionMassG!.hashCode);

  @override
  String toString() => 'Food[basis=$basis, calculable=$calculable, key=$key, name=$name, portionMassG=$portionMassG]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'basis'] = this.basis;
      json[r'calculable'] = this.calculable;
      json[r'key'] = this.key;
      json[r'name'] = this.name;
    if (this.portionMassG != null) {
      json[r'portion_mass_g'] = this.portionMassG;
    } else {
      json[r'portion_mass_g'] = null;
    }
    return json;
  }

  /// Returns a new [Food] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Food? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'basis'), 'Required key "Food[basis]" is missing from JSON.');
        assert(json[r'basis'] != null, 'Required key "Food[basis]" has a null value in JSON.');
        assert(json.containsKey(r'calculable'), 'Required key "Food[calculable]" is missing from JSON.');
        assert(json[r'calculable'] != null, 'Required key "Food[calculable]" has a null value in JSON.');
        assert(json.containsKey(r'key'), 'Required key "Food[key]" is missing from JSON.');
        assert(json[r'key'] != null, 'Required key "Food[key]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "Food[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "Food[name]" has a null value in JSON.');
        assert(json.containsKey(r'portion_mass_g'), 'Required key "Food[portion_mass_g]" is missing from JSON.');
        return true;
      }());

      return Food(
        basis: FoodBasis.fromJson(json[r'basis'])!,
        calculable: mapValueOfType<bool>(json, r'calculable')!,
        key: mapValueOfType<String>(json, r'key')!,
        name: LocalizedName.fromJson(json[r'name'])!,
        portionMassG: json[r'portion_mass_g'] == null
            ? null
            : num.parse('${json[r'portion_mass_g']}'),
      );
    }
    return null;
  }

  static List<Food> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Food>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Food.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Food> mapFromJson(dynamic json) {
    final map = <String, Food>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Food.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Food-objects as value to a dart map
  static Map<String, List<Food>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Food>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Food.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'basis',
    'calculable',
    'key',
    'name',
    'portion_mass_g',
  };
}

