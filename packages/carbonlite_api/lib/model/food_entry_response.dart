//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FoodEntryResponse {
  /// Returns a new [FoodEntryResponse] instance.
  FoodEntryResponse({
    required this.amount,
    required this.foodKey,
    required this.massG,
    required this.meal,
    required this.unit,
  });

  num amount;

  String foodKey;

  num massG;

  Meal meal;

  FoodUnit unit;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FoodEntryResponse &&
    other.amount == amount &&
    other.foodKey == foodKey &&
    other.massG == massG &&
    other.meal == meal &&
    other.unit == unit;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (amount.hashCode) +
    (foodKey.hashCode) +
    (massG.hashCode) +
    (meal.hashCode) +
    (unit.hashCode);

  @override
  String toString() => 'FoodEntryResponse[amount=$amount, foodKey=$foodKey, massG=$massG, meal=$meal, unit=$unit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'amount'] = this.amount;
      json[r'food_key'] = this.foodKey;
      json[r'mass_g'] = this.massG;
      json[r'meal'] = this.meal;
      json[r'unit'] = this.unit;
    return json;
  }

  /// Returns a new [FoodEntryResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FoodEntryResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'amount'), 'Required key "FoodEntryResponse[amount]" is missing from JSON.');
        assert(json[r'amount'] != null, 'Required key "FoodEntryResponse[amount]" has a null value in JSON.');
        assert(json.containsKey(r'food_key'), 'Required key "FoodEntryResponse[food_key]" is missing from JSON.');
        assert(json[r'food_key'] != null, 'Required key "FoodEntryResponse[food_key]" has a null value in JSON.');
        assert(json.containsKey(r'mass_g'), 'Required key "FoodEntryResponse[mass_g]" is missing from JSON.');
        assert(json[r'mass_g'] != null, 'Required key "FoodEntryResponse[mass_g]" has a null value in JSON.');
        assert(json.containsKey(r'meal'), 'Required key "FoodEntryResponse[meal]" is missing from JSON.');
        assert(json[r'meal'] != null, 'Required key "FoodEntryResponse[meal]" has a null value in JSON.');
        assert(json.containsKey(r'unit'), 'Required key "FoodEntryResponse[unit]" is missing from JSON.');
        assert(json[r'unit'] != null, 'Required key "FoodEntryResponse[unit]" has a null value in JSON.');
        return true;
      }());

      return FoodEntryResponse(
        amount: num.parse('${json[r'amount']}'),
        foodKey: mapValueOfType<String>(json, r'food_key')!,
        massG: num.parse('${json[r'mass_g']}'),
        meal: Meal.fromJson(json[r'meal'])!,
        unit: FoodUnit.fromJson(json[r'unit'])!,
      );
    }
    return null;
  }

  static List<FoodEntryResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FoodEntryResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FoodEntryResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FoodEntryResponse> mapFromJson(dynamic json) {
    final map = <String, FoodEntryResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FoodEntryResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FoodEntryResponse-objects as value to a dart map
  static Map<String, List<FoodEntryResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FoodEntryResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FoodEntryResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'amount',
    'food_key',
    'mass_g',
    'meal',
    'unit',
  };
}

