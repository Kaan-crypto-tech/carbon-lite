//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DeletionResponse {
  /// Returns a new [DeletionResponse] instance.
  DeletionResponse({
    required this.completedAt,
    required this.id,
    required this.kind,
    required this.status,
  });

  DateTime completedAt;

  String id;

  DeletionResponseKindEnum kind;

  DeletionResponseStatusEnum status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeletionResponse &&
    other.completedAt == completedAt &&
    other.id == id &&
    other.kind == kind &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (completedAt.hashCode) +
    (id.hashCode) +
    (kind.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'DeletionResponse[completedAt=$completedAt, id=$id, kind=$kind, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'completed_at'] = this.completedAt.toUtc().toIso8601String();
      json[r'id'] = this.id;
      json[r'kind'] = this.kind;
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [DeletionResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DeletionResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'completed_at'), 'Required key "DeletionResponse[completed_at]" is missing from JSON.');
        assert(json[r'completed_at'] != null, 'Required key "DeletionResponse[completed_at]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "DeletionResponse[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "DeletionResponse[id]" has a null value in JSON.');
        assert(json.containsKey(r'kind'), 'Required key "DeletionResponse[kind]" is missing from JSON.');
        assert(json[r'kind'] != null, 'Required key "DeletionResponse[kind]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "DeletionResponse[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "DeletionResponse[status]" has a null value in JSON.');
        return true;
      }());

      return DeletionResponse(
        completedAt: mapDateTime(json, r'completed_at', r'')!,
        id: mapValueOfType<String>(json, r'id')!,
        kind: DeletionResponseKindEnum.fromJson(json[r'kind'])!,
        status: DeletionResponseStatusEnum.fromJson(json[r'status'])!,
      );
    }
    return null;
  }

  static List<DeletionResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeletionResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeletionResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeletionResponse> mapFromJson(dynamic json) {
    final map = <String, DeletionResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DeletionResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeletionResponse-objects as value to a dart map
  static Map<String, List<DeletionResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeletionResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeletionResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'completed_at',
    'id',
    'kind',
    'status',
  };
}


enum DeletionResponseKindEnum {
  account._(r'account'),
  ;

  /// Instantiate a new enum with the provided value.
  const DeletionResponseKindEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [DeletionResponseKindEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static DeletionResponseKindEnum? fromJson(dynamic value) => DeletionResponseKindEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [DeletionResponseKindEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<DeletionResponseKindEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeletionResponseKindEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeletionResponseKindEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeletionResponseKindEnum] to String,
/// and [decode] dynamic data back to [DeletionResponseKindEnum].
class DeletionResponseKindEnumTypeTransformer {
  factory DeletionResponseKindEnumTypeTransformer() => _instance ??= const DeletionResponseKindEnumTypeTransformer._();

  const DeletionResponseKindEnumTypeTransformer._();

  String encode(DeletionResponseKindEnum data) => data._value;

  /// Returns the instance of [DeletionResponseKindEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeletionResponseKindEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is DeletionResponseKindEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'account': return DeletionResponseKindEnum.account;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static DeletionResponseKindEnumTypeTransformer? _instance;
}



enum DeletionResponseStatusEnum {
  completed._(r'completed'),
  ;

  /// Instantiate a new enum with the provided value.
  const DeletionResponseStatusEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [DeletionResponseStatusEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static DeletionResponseStatusEnum? fromJson(dynamic value) => DeletionResponseStatusEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [DeletionResponseStatusEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<DeletionResponseStatusEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeletionResponseStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeletionResponseStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [DeletionResponseStatusEnum] to String,
/// and [decode] dynamic data back to [DeletionResponseStatusEnum].
class DeletionResponseStatusEnumTypeTransformer {
  factory DeletionResponseStatusEnumTypeTransformer() => _instance ??= const DeletionResponseStatusEnumTypeTransformer._();

  const DeletionResponseStatusEnumTypeTransformer._();

  String encode(DeletionResponseStatusEnum data) => data._value;

  /// Returns the instance of [DeletionResponseStatusEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  DeletionResponseStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is DeletionResponseStatusEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'completed': return DeletionResponseStatusEnum.completed;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static DeletionResponseStatusEnumTypeTransformer? _instance;
}


