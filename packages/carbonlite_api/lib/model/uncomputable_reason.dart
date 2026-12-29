//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


enum UncomputableReason {
  missingFactor._(r'missing_factor'),
  unspecifiedFood._(r'unspecified_food'),
  unapprovedPortion._(r'unapproved_portion'),
  unsupportedMode._(r'unsupported_mode'),
  missingFuelConsumption._(r'missing_fuel_consumption'),
  missingChargingEfficiency._(r'missing_charging_efficiency'),
  ;

  /// Instantiate a new enum with the provided value.
  const UncomputableReason._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [UncomputableReason] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static UncomputableReason? fromJson(dynamic value) => UncomputableReasonTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [UncomputableReason]
  /// that were successfully decoded from the passed [JSON][json].
  static List<UncomputableReason> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UncomputableReason>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UncomputableReason.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [UncomputableReason] to String,
/// and [decode] dynamic data back to [UncomputableReason].
class UncomputableReasonTypeTransformer {
  factory UncomputableReasonTypeTransformer() => _instance ??= const UncomputableReasonTypeTransformer._();

  const UncomputableReasonTypeTransformer._();

  /// Encodes this enum as a value suitable for JSON.
  String encode(UncomputableReason data) => data._value;

  /// Returns the instance of [UncomputableReason] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  UncomputableReason? decode(dynamic data, {bool allowNull = true}) {
    if (data is UncomputableReason) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'missing_factor': return UncomputableReason.missingFactor;
        case r'unspecified_food': return UncomputableReason.unspecifiedFood;
        case r'unapproved_portion': return UncomputableReason.unapprovedPortion;
        case r'unsupported_mode': return UncomputableReason.unsupportedMode;
        case r'missing_fuel_consumption': return UncomputableReason.missingFuelConsumption;
        case r'missing_charging_efficiency': return UncomputableReason.missingChargingEfficiency;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static UncomputableReasonTypeTransformer? _instance;
}

