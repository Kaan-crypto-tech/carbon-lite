//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeletionRequest {
  /// Returns a new [DeletionRequest] instance.
  DeletionRequest({
    required this.kind,
  });

  DeletionRequestKindEnum kind;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeletionRequest &&
    other.kind == kind;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode);

  @override
  String toString() => 'DeletionRequest[kind=$kind]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
    return json;
  }

  /// Returns a new [DeletionRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeletionRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'kind'), 'Required key "DeletionRequest[kind]" is missing from JSON.');
        assert(json[r'kind'] != null, 'Required key "DeletionRequest[kind]" has a null value in JSON.');
        return true;
      }());

      return DeletionRequest(
        kind: DeletionRequestKindEnum.fromJson(json[r'kind'])!,
      );
    }
    return null;
  }

  static List<DeletionRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeletionRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeletionRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeletionRequest> mapFromJson(dynamic json) {
    final map = <String, DeletionRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeletionRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeletionRequest-objects as value to a dart map
  static Map<String, List<DeletionRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeletionRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeletionRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
  };
}


enum DeletionRequestKindEnum {
  account._(r'account'),
  ;

  /// Instantiate a new enum with the provided value.
  const DeletionRequestKindEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [DeletionRequestKindEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static DeletionRequestKindEnum? fromJson(dynamic value) => DeletionRequestKindEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [DeletionRequestKindEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<DeletionRequestKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeletionRequestKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeletionRequestKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeletionRequestKindEnum] to String,
/// and [decode] dynamic data back to [DeletionRequestKindEnum].
class DeletionRequestKindEnumTypeTransformer {
  factory DeletionRequestKindEnumTypeTransformer() => _instance ??= const DeletionRequestKindEnumTypeTransformer._();

  const DeletionRequestKindEnumTypeTransformer._();

  String encode(DeletionRequestKindEnum data) => data._value;

  /// Returns the instance of [DeletionRequestKindEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeletionRequestKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is DeletionRequestKindEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'account': return DeletionRequestKindEnum.account;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static DeletionRequestKindEnumTypeTransformer? _instance;
}


