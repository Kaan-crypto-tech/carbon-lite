//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

/// What a total covers. It never claims that the whole day was logged.
enum TotalStatus {
  empty._(r'empty'),
  calculated._(r'calculated'),
  partial._(r'partial'),
  uncomputable._(r'uncomputable'),
  ;

  /// Instantiate a new enum with the provided value.
  const TotalStatus._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [TotalStatus] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static TotalStatus? fromJson(dynamic value) => TotalStatusTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [TotalStatus]
  /// that were successfully decoded from the passed [JSON][json].
  static List<TotalStatus> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TotalStatus>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TotalStatus.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [TotalStatus] to String,
/// and [decode] dynamic data back to [TotalStatus].
class TotalStatusTypeTransformer {
  factory TotalStatusTypeTransformer() => _instance ??= const TotalStatusTypeTransformer._();

  const TotalStatusTypeTransformer._();

  /// Encodes this enum as a value suitable for JSON.
  String encode(TotalStatus data) => data._value;

  /// Returns the instance of [TotalStatus] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  TotalStatus? decode(dynamic data, {bool allowNull = true}) {
    if (data is TotalStatus) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'empty': return TotalStatus.empty;
        case r'calculated': return TotalStatus.calculated;
        case r'partial': return TotalStatus.partial;
        case r'uncomputable': return TotalStatus.uncomputable;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static TotalStatusTypeTransformer? _instance;
}

