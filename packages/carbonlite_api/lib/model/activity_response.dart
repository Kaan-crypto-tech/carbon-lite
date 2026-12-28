//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ActivityResponse {
  /// Returns a new [ActivityResponse] instance.
  ActivityResponse({
    required this.category,
    required this.food,
    required this.id,
    required this.localDate,
    required this.provenance,
    required this.result,
    required this.revision,
    required this.timezone,
    required this.updatedAt,
  });

  ActivityResponseCategoryEnum category;

  FoodEntryResponse food;

  String id;

  DateTime localDate;

  EntryProvenance provenance;

  EstimatedResult result;

  int revision;

  String timezone;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ActivityResponse &&
    other.category == category &&
    other.food == food &&
    other.id == id &&
    other.localDate == localDate &&
    other.provenance == provenance &&
    other.result == result &&
    other.revision == revision &&
    other.timezone == timezone &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (category.hashCode) +
    (food.hashCode) +
    (id.hashCode) +
    (localDate.hashCode) +
    (provenance.hashCode) +
    (result.hashCode) +
    (revision.hashCode) +
    (timezone.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'ActivityResponse[category=$category, food=$food, id=$id, localDate=$localDate, provenance=$provenance, result=$result, revision=$revision, timezone=$timezone, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'category'] = this.category;
      json[r'food'] = this.food;
      json[r'id'] = this.id;
      json[r'local_date'] = _dateFormatter.format(this.localDate);
      json[r'provenance'] = this.provenance;
      json[r'result'] = this.result;
      json[r'revision'] = this.revision;
      json[r'timezone'] = this.timezone;
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [ActivityResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ActivityResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'category'), 'Required key "ActivityResponse[category]" is missing from JSON.');
        assert(json[r'category'] != null, 'Required key "ActivityResponse[category]" has a null value in JSON.');
        assert(json.containsKey(r'food'), 'Required key "ActivityResponse[food]" is missing from JSON.');
        assert(json[r'food'] != null, 'Required key "ActivityResponse[food]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "ActivityResponse[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "ActivityResponse[id]" has a null value in JSON.');
        assert(json.containsKey(r'local_date'), 'Required key "ActivityResponse[local_date]" is missing from JSON.');
        assert(json[r'local_date'] != null, 'Required key "ActivityResponse[local_date]" has a null value in JSON.');
        assert(json.containsKey(r'provenance'), 'Required key "ActivityResponse[provenance]" is missing from JSON.');
        assert(json[r'provenance'] != null, 'Required key "ActivityResponse[provenance]" has a null value in JSON.');
        assert(json.containsKey(r'result'), 'Required key "ActivityResponse[result]" is missing from JSON.');
        assert(json[r'result'] != null, 'Required key "ActivityResponse[result]" has a null value in JSON.');
        assert(json.containsKey(r'revision'), 'Required key "ActivityResponse[revision]" is missing from JSON.');
        assert(json[r'revision'] != null, 'Required key "ActivityResponse[revision]" has a null value in JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "ActivityResponse[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "ActivityResponse[timezone]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "ActivityResponse[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "ActivityResponse[updated_at]" has a null value in JSON.');
        return true;
      }());

      return ActivityResponse(
        category: ActivityResponseCategoryEnum.fromJson(json[r'category'])!,
        food: FoodEntryResponse.fromJson(json[r'food'])!,
        id: mapValueOfType<String>(json, r'id')!,
        localDate: mapDateTime(json, r'local_date', r'')!,
        provenance: EntryProvenance.fromJson(json[r'provenance'])!,
        result: EstimatedResult.fromJson(json[r'result'])!,
        revision: mapValueOfType<int>(json, r'revision')!,
        timezone: mapValueOfType<String>(json, r'timezone')!,
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
      );
    }
    return null;
  }

  static List<ActivityResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ActivityResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ActivityResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ActivityResponse> mapFromJson(dynamic json) {
    final map = <String, ActivityResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ActivityResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ActivityResponse-objects as value to a dart map
  static Map<String, List<ActivityResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ActivityResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ActivityResponse.listFromJson(entry.value, growable: growable,);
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
    'provenance',
    'result',
    'revision',
    'timezone',
    'updated_at',
  };
}


enum ActivityResponseCategoryEnum {
  food._(r'food'),
  ;

  /// Instantiate a new enum with the provided value.
  const ActivityResponseCategoryEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [ActivityResponseCategoryEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static ActivityResponseCategoryEnum? fromJson(dynamic value) => ActivityResponseCategoryEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [ActivityResponseCategoryEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<ActivityResponseCategoryEnum> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ActivityResponseCategoryEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ActivityResponseCategoryEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ActivityResponseCategoryEnum] to String,
/// and [decode] dynamic data back to [ActivityResponseCategoryEnum].
class ActivityResponseCategoryEnumTypeTransformer {
  factory ActivityResponseCategoryEnumTypeTransformer() => _instance ??= const ActivityResponseCategoryEnumTypeTransformer._();

  const ActivityResponseCategoryEnumTypeTransformer._();

  String encode(ActivityResponseCategoryEnum data) => data._value;

  /// Returns the instance of [ActivityResponseCategoryEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ActivityResponseCategoryEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is ActivityResponseCategoryEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'food': return ActivityResponseCategoryEnum.food;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static ActivityResponseCategoryEnumTypeTransformer? _instance;
}


