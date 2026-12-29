//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


enum ConsumptionUnit {
  lPer100km._(r'L_per_100km'),
  kWhPer100km._(r'kWh_per_100km'),
  ;

  /// Instantiate a new enum with the provided value.
  const ConsumptionUnit._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [ConsumptionUnit] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static ConsumptionUnit? fromJson(dynamic value) => ConsumptionUnitTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [ConsumptionUnit]
  /// that were successfully decoded from the passed [JSON][json].
  static List<ConsumptionUnit> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ConsumptionUnit>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ConsumptionUnit.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ConsumptionUnit] to String,
/// and [decode] dynamic data back to [ConsumptionUnit].
class ConsumptionUnitTypeTransformer {
  factory ConsumptionUnitTypeTransformer() => _instance ??= const ConsumptionUnitTypeTransformer._();

  const ConsumptionUnitTypeTransformer._();

  /// Encodes this enum as a value suitable for JSON.
  String encode(ConsumptionUnit data) => data._value;

  /// Returns the instance of [ConsumptionUnit] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ConsumptionUnit? decode(dynamic data, {bool allowNull = true}) {
    if (data is ConsumptionUnit) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'L_per_100km': return ConsumptionUnit.lPer100km;
        case r'kWh_per_100km': return ConsumptionUnit.kWhPer100km;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static ConsumptionUnitTypeTransformer? _instance;
}

