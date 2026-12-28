//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


enum CalculationMethod {
  emissionFactor._(r'emission_factor'),
  noOperationalEmissions._(r'no_operational_emissions'),
  ;

  /// Instantiate a new enum with the provided value.
  const CalculationMethod._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [CalculationMethod] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static CalculationMethod? fromJson(dynamic value) => CalculationMethodTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [CalculationMethod]
  /// that were successfully decoded from the passed [JSON][json].
  static List<CalculationMethod> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CalculationMethod>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CalculationMethod.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [CalculationMethod] to String,
/// and [decode] dynamic data back to [CalculationMethod].
class CalculationMethodTypeTransformer {
  factory CalculationMethodTypeTransformer() => _instance ??= const CalculationMethodTypeTransformer._();

  const CalculationMethodTypeTransformer._();

  /// Encodes this enum as a value suitable for JSON.
  String encode(CalculationMethod data) => data._value;

  /// Returns the instance of [CalculationMethod] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  CalculationMethod? decode(dynamic data, {bool allowNull = true}) {
    if (data is CalculationMethod) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'emission_factor': return CalculationMethod.emissionFactor;
        case r'no_operational_emissions': return CalculationMethod.noOperationalEmissions;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static CalculationMethodTypeTransformer? _instance;
}

