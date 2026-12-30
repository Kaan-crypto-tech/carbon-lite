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
    this.food,
    required this.id,
    required this.localDate,
    required this.operationId,
    required this.provenance,
    this.routineId,
    required this.timezone,
    this.transport,
  });

  /// Names the entry that is given.
  Category category;

  FoodEntry? food;

  /// Chosen by the client, so a retry cannot create a duplicate.
  String id;

  DateTime localDate;

  /// New for every change. Repeat it unchanged when retrying the same request.
  String operationId;

  EntryProvenance provenance;

  /// The routine whose suggestion for this day is answered.
  String? routineId;

  String timezone;

  TransportEntry? transport;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ActivityCreate &&
    other.category == category &&
    other.food == food &&
    other.id == id &&
    other.localDate == localDate &&
    other.operationId == operationId &&
    other.provenance == provenance &&
    other.routineId == routineId &&
    other.timezone == timezone &&
    other.transport == transport;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (category.hashCode) +
    (food == null ? 0 : food!.hashCode) +
    (id.hashCode) +
    (localDate.hashCode) +
    (operationId.hashCode) +
    (provenance.hashCode) +
    (routineId == null ? 0 : routineId!.hashCode) +
    (timezone.hashCode) +
    (transport == null ? 0 : transport!.hashCode);

  @override
  String toString() => 'ActivityCreate[category=$category, food=$food, id=$id, localDate=$localDate, operationId=$operationId, provenance=$provenance, routineId=$routineId, timezone=$timezone, transport=$transport]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'category'] = this.category;
    if (this.food != null) {
      json[r'food'] = this.food;
    } else {
      json[r'food'] = null;
    }
      json[r'id'] = this.id;
      json[r'local_date'] = _dateFormatter.format(this.localDate);
      json[r'operation_id'] = this.operationId;
      json[r'provenance'] = this.provenance;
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
        category: Category.fromJson(json[r'category'])!,
        food: FoodEntry.fromJson(json[r'food']),
        id: mapValueOfType<String>(json, r'id')!,
        localDate: mapDateTime(json, r'local_date', r'')!,
        operationId: mapValueOfType<String>(json, r'operation_id')!,
        provenance: EntryProvenance.fromJson(json[r'provenance'])!,
        routineId: mapValueOfType<String>(json, r'routine_id'),
        timezone: mapValueOfType<String>(json, r'timezone')!,
        transport: TransportEntry.fromJson(json[r'transport']),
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
    'id',
    'local_date',
    'operation_id',
    'provenance',
    'timezone',
  };
}

