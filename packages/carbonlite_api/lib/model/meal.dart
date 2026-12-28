//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


enum Meal {
  breakfast._(r'breakfast'),
  lunch._(r'lunch'),
  dinner._(r'dinner'),
  snack._(r'snack'),
  wholeDay._(r'whole_day'),
  ;

  /// Instantiate a new enum with the provided value.
  const Meal._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [Meal] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static Meal? fromJson(dynamic value) => MealTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [Meal]
  /// that were successfully decoded from the passed [JSON][json].
  static List<Meal> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Meal>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Meal.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [Meal] to String,
/// and [decode] dynamic data back to [Meal].
class MealTypeTransformer {
  factory MealTypeTransformer() => _instance ??= const MealTypeTransformer._();

  const MealTypeTransformer._();

  /// Encodes this enum as a value suitable for JSON.
  String encode(Meal data) => data._value;

  /// Returns the instance of [Meal] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  Meal? decode(dynamic data, {bool allowNull = true}) {
    if (data is Meal) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'breakfast': return Meal.breakfast;
        case r'lunch': return Meal.lunch;
        case r'dinner': return Meal.dinner;
        case r'snack': return Meal.snack;
        case r'whole_day': return Meal.wholeDay;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static MealTypeTransformer? _instance;
}

