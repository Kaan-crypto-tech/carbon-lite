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
    required this.comparison,
    required this.food,
    required this.id,
    required this.localDate,
    required this.provenance,
    required this.result,
    required this.revision,
    required this.routineId,
    required this.timezone,
    required this.transport,
    required this.updatedAt,
  });

  Category category;

  Comparison? comparison;

  FoodEntryResponse? food;

  String id;

  DateTime localDate;

  EntryProvenance provenance;

  EstimatedResult result;

  int revision;

  String? routineId;

  String timezone;

  TransportEntryResponse? transport;

  DateTime updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ActivityResponse &&
    other.category == category &&
    other.comparison == comparison &&
    other.food == food &&
    other.id == id &&
    other.localDate == localDate &&
    other.provenance == provenance &&
    other.result == result &&
    other.revision == revision &&
    other.routineId == routineId &&
    other.timezone == timezone &&
    other.transport == transport &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (category.hashCode) +
    (comparison == null ? 0 : comparison!.hashCode) +
    (food == null ? 0 : food!.hashCode) +
    (id.hashCode) +
    (localDate.hashCode) +
    (provenance.hashCode) +
    (result.hashCode) +
    (revision.hashCode) +
    (routineId == null ? 0 : routineId!.hashCode) +
    (timezone.hashCode) +
    (transport == null ? 0 : transport!.hashCode) +
    (updatedAt.hashCode);

  @override
  String toString() => 'ActivityResponse[category=$category, comparison=$comparison, food=$food, id=$id, localDate=$localDate, provenance=$provenance, result=$result, revision=$revision, routineId=$routineId, timezone=$timezone, transport=$transport, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'category'] = this.category;
    if (this.comparison != null) {
      json[r'comparison'] = this.comparison;
    } else {
      json[r'comparison'] = null;
    }
    if (this.food != null) {
      json[r'food'] = this.food;
    } else {
      json[r'food'] = null;
    }
      json[r'id'] = this.id;
      json[r'local_date'] = _dateFormatter.format(this.localDate);
      json[r'provenance'] = this.provenance;
      json[r'result'] = this.result;
      json[r'revision'] = this.revision;
    if (this.routineId != null) {
      json[r'routine_id'] = this.routineId;
    } else {
      json[r'routine_id'] = null;
    }
      json[r'timezone'] = this.timezone;
    if (this.transport != null) {
      json[r'transport'] = this.transport;
    } else {
      json[r'transport'] = null;
    }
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
        assert(json.containsKey(r'comparison'), 'Required key "ActivityResponse[comparison]" is missing from JSON.');
        assert(json.containsKey(r'food'), 'Required key "ActivityResponse[food]" is missing from JSON.');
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
        assert(json.containsKey(r'routine_id'), 'Required key "ActivityResponse[routine_id]" is missing from JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "ActivityResponse[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "ActivityResponse[timezone]" has a null value in JSON.');
        assert(json.containsKey(r'transport'), 'Required key "ActivityResponse[transport]" is missing from JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "ActivityResponse[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "ActivityResponse[updated_at]" has a null value in JSON.');
        return true;
      }());

      return ActivityResponse(
        category: Category.fromJson(json[r'category'])!,
        comparison: Comparison.fromJson(json[r'comparison']),
        food: FoodEntryResponse.fromJson(json[r'food']),
        id: mapValueOfType<String>(json, r'id')!,
        localDate: mapDateTime(json, r'local_date', r'')!,
        provenance: EntryProvenance.fromJson(json[r'provenance'])!,
        result: EstimatedResult.fromJson(json[r'result'])!,
        revision: mapValueOfType<int>(json, r'revision')!,
        routineId: mapValueOfType<String>(json, r'routine_id'),
        timezone: mapValueOfType<String>(json, r'timezone')!,
        transport: TransportEntryResponse.fromJson(json[r'transport']),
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
    'comparison',
    'food',
    'id',
    'local_date',
    'provenance',
    'result',
    'revision',
    'routine_id',
    'timezone',
    'transport',
    'updated_at',
  };
}

