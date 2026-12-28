//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

/// How sure the user is of the amount. The app never claims a measurement.
enum EntryProvenance {
  userReported._(r'user_reported'),
  approximate._(r'approximate'),
  ;

  /// Instantiate a new enum with the provided value.
  const EntryProvenance._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [EntryProvenance] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static EntryProvenance? fromJson(dynamic value) => EntryProvenanceTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [EntryProvenance]
  /// that were successfully decoded from the passed [JSON][json].
  static List<EntryProvenance> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EntryProvenance>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EntryProvenance.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [EntryProvenance] to String,
/// and [decode] dynamic data back to [EntryProvenance].
class EntryProvenanceTypeTransformer {
  factory EntryProvenanceTypeTransformer() => _instance ??= const EntryProvenanceTypeTransformer._();

  const EntryProvenanceTypeTransformer._();

  /// Encodes this enum as a value suitable for JSON.
  String encode(EntryProvenance data) => data._value;

  /// Returns the instance of [EntryProvenance] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  EntryProvenance? decode(dynamic data, {bool allowNull = true}) {
    if (data is EntryProvenance) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'user_reported': return EntryProvenance.userReported;
        case r'approximate': return EntryProvenance.approximate;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static EntryProvenanceTypeTransformer? _instance;
}

