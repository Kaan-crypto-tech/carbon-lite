//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ActivityCreate {
  /// Returns a new [ActivityCreate] instance.
  ActivityCreate({
    required this.category,
    required this.food,
    required this.id,
    required this.localDate,
    required this.operationId,
    required this.provenance,
    required this.timezone,
  });

  ActivityCreateCategoryEnum category;

  FoodEntry food;

  /// Chosen by the client, so a retry cannot create a duplicate.
  String id;

  DateTime localDate;

  /// New for every change. Repeat it unchanged when retrying the same request.
  String operationId;

  EntryProvenance provenance;

  String timezone;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ActivityCreate &&
    other.category == category &&
    other.food == food &&
    other.id == id &&
    other.localDate == localDate &&
    other.operationId == operationId &&
    other.provenance == provenance &&
    other.timezone == timezone;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (category.hashCode) +
    (food.hashCode) +
    (id.hashCode) +
    (localDate.hashCode) +
    (operationId.hashCode) +
    (provenance.hashCode) +
    (timezone.hashCode);

  @override
  String toString() => 'ActivityCreate[category=$category, food=$food, id=$id, localDate=$localDate, operationId=$operationId, provenance=$provenance, timezone=$timezone]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'category'] = this.category;
      json[r'food'] = this.food;
      json[r'id'] = this.id;
      json[r'local_date'] = _dateFormatter.format(this.localDate);
      json[r'operation_id'] = this.operationId;
      json[r'provenance'] = this.provenance;
      json[r'timezone'] = this.timezone;
    return json;
  }

  /// Returns a new [ActivityCreate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ActivityCreate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'category'), 'Required key "ActivityCreate[category]" is missing from JSON.');
        assert(json[r'category'] != null, 'Required key "ActivityCreate[category]" has a null value in JSON.');
        assert(json.containsKey(r'food'), 'Required key "ActivityCreate[food]" is missing from JSON.');
        assert(json[r'food'] != null, 'Required key "ActivityCreate[food]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "ActivityCreate[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "ActivityCreate[id]" has a null value in JSON.');
        assert(json.containsKey(r'local_date'), 'Required key "ActivityCreate[local_date]" is missing from JSON.');
        assert(json[r'local_date'] != null, 'Required key "ActivityCreate[local_date]" has a null value in JSON.');
        assert(json.containsKey(r'operation_id'), 'Required key "ActivityCreate[operation_id]" is missing from JSON.');
        assert(json[r'operation_id'] != null, 'Required key "ActivityCreate[operation_id]" has a null value in JSON.');
        assert(json.containsKey(r'provenance'), 'Required key "ActivityCreate[provenance]" is missing from JSON.');
        assert(json[r'provenance'] != null, 'Required key "ActivityCreate[provenance]" has a null value in JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "ActivityCreate[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "ActivityCreate[timezone]" has a null value in JSON.');
        return true;
      }());

      return ActivityCreate(
        category: ActivityCreateCategoryEnum.fromJson(json[r'category'])!,
        food: FoodEntry.fromJson(json[r'food'])!,
        id: mapValueOfType<String>(json, r'id')!,
        localDate: mapDateTime(json, r'local_date', r'')!,
        operationId: mapValueOfType<String>(json, r'operation_id')!,
        provenance: EntryProvenance.fromJson(json[r'provenance'])!,
        timezone: mapValueOfType<String>(json, r'timezone')!,
      );
    }
    return null;
  }

  static List<ActivityCreate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ActivityCreate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ActivityCreate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ActivityCreate> mapFromJson(dynamic json) {
    final map = <String, ActivityCreate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ActivityCreate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ActivityCreate-objects as value to a dart map
  static Map<String, List<ActivityCreate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ActivityCreate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ActivityCreate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'category',
    'food',
    'id',
    'local_date',
    'operation_id',
    'provenance',
    'timezone',
  };
}


enum ActivityCreateCategoryEnum {
  food._(r'food'),
  ;

  /// Instantiate a new enum with the provided value.
  const ActivityCreateCategoryEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [ActivityCreateCategoryEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static ActivityCreateCategoryEnum? fromJson(dynamic value) => ActivityCreateCategoryEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [ActivityCreateCategoryEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<ActivityCreateCategoryEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ActivityCreateCategoryEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ActivityCreateCategoryEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ActivityCreateCategoryEnum] to String,
/// and [decode] dynamic data back to [ActivityCreateCategoryEnum].
class ActivityCreateCategoryEnumTypeTransformer {
  factory ActivityCreateCategoryEnumTypeTransformer() => _instance ??= const ActivityCreateCategoryEnumTypeTransformer._();

  const ActivityCreateCategoryEnumTypeTransformer._();

  String encode(ActivityCreateCategoryEnum data) => data._value;

  /// Returns the instance of [ActivityCreateCategoryEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ActivityCreateCategoryEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is ActivityCreateCategoryEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'food': return ActivityCreateCategoryEnum.food;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static ActivityCreateCategoryEnumTypeTransformer? _instance;
}


