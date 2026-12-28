//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FoodEntry {
  /// Returns a new [FoodEntry] instance.
  FoodEntry({
    required this.amount,
    required this.foodKey,
    required this.meal,
    required this.unit,
  });

  /// At most two decimals.
  ///
  /// Minimum value: 0.0
  /// Maximum value: 10000.0
  num amount;

  String foodKey;

  Meal meal;

  FoodUnit unit;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FoodEntry &&
    other.amount == amount &&
    other.foodKey == foodKey &&
    other.meal == meal &&
    other.unit == unit;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (amount.hashCode) +
    (foodKey.hashCode) +
    (meal.hashCode) +
    (unit.hashCode);

  @override
  String toString() => 'FoodEntry[amount=$amount, foodKey=$foodKey, meal=$meal, unit=$unit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'amount'] = this.amount;
      json[r'food_key'] = this.foodKey;
      json[r'meal'] = this.meal;
      json[r'unit'] = this.unit;
    return json;
  }

  /// Returns a new [FoodEntry] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FoodEntry? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'amount'), 'Required key "FoodEntry[amount]" is missing from JSON.');
        assert(json[r'amount'] != null, 'Required key "FoodEntry[amount]" has a null value in JSON.');
        assert(json.containsKey(r'food_key'), 'Required key "FoodEntry[food_key]" is missing from JSON.');
        assert(json[r'food_key'] != null, 'Required key "FoodEntry[food_key]" has a null value in JSON.');
        assert(json.containsKey(r'meal'), 'Required key "FoodEntry[meal]" is missing from JSON.');
        assert(json[r'meal'] != null, 'Required key "FoodEntry[meal]" has a null value in JSON.');
        assert(json.containsKey(r'unit'), 'Required key "FoodEntry[unit]" is missing from JSON.');
        assert(json[r'unit'] != null, 'Required key "FoodEntry[unit]" has a null value in JSON.');
        return true;
      }());

      return FoodEntry(
        amount: num.parse('${json[r'amount']}'),
        foodKey: mapValueOfType<String>(json, r'food_key')!,
        meal: Meal.fromJson(json[r'meal'])!,
        unit: FoodUnit.fromJson(json[r'unit'])!,
      );
    }
    return null;
  }

  static List<FoodEntry> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FoodEntry>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FoodEntry.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FoodEntry> mapFromJson(dynamic json) {
    final map = <String, FoodEntry>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FoodEntry.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FoodEntry-objects as value to a dart map
  static Map<String, List<FoodEntry>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FoodEntry>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FoodEntry.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'amount',
    'food_key',
    'meal',
    'unit',
  };
}

