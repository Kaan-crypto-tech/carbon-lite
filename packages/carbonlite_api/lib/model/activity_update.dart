//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ActivityUpdate {
  /// Returns a new [ActivityUpdate] instance.
  ActivityUpdate({
    required this.expectedRevision,
    this.food,
    required this.localDate,
    required this.operationId,
    required this.provenance,
    required this.timezone,
    this.transport,
  });

  /// Minimum value: 1
  int expectedRevision;

  FoodEntry? food;

  DateTime localDate;

  /// New for every change. Repeat it unchanged when retrying the same request.
  String operationId;

  EntryProvenance provenance;

  String timezone;

  TransportEntry? transport;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ActivityUpdate &&
    other.expectedRevision == expectedRevision &&
    other.food == food &&
    other.localDate == localDate &&
    other.operationId == operationId &&
    other.provenance == provenance &&
    other.timezone == timezone &&
    other.transport == transport;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (expectedRevision.hashCode) +
    (food == null ? 0 : food!.hashCode) +
    (localDate.hashCode) +
    (operationId.hashCode) +
    (provenance.hashCode) +
    (timezone.hashCode) +
    (transport == null ? 0 : transport!.hashCode);

  @override
  String toString() => 'ActivityUpdate[expectedRevision=$expectedRevision, food=$food, localDate=$localDate, operationId=$operationId, provenance=$provenance, timezone=$timezone, transport=$transport]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'expected_revision'] = this.expectedRevision;
    if (this.food != null) {
      json[r'food'] = this.food;
    } else {
      json[r'food'] = null;
    }
      json[r'local_date'] = _dateFormatter.format(this.localDate);
      json[r'operation_id'] = this.operationId;
      json[r'provenance'] = this.provenance;
      json[r'timezone'] = this.timezone;
    if (this.transport != null) {
      json[r'transport'] = this.transport;
    } else {
      json[r'transport'] = null;
    }
    return json;
  }

  /// Returns a new [ActivityUpdate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ActivityUpdate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'expected_revision'), 'Required key "ActivityUpdate[expected_revision]" is missing from JSON.');
        assert(json[r'expected_revision'] != null, 'Required key "ActivityUpdate[expected_revision]" has a null value in JSON.');
        assert(json.containsKey(r'local_date'), 'Required key "ActivityUpdate[local_date]" is missing from JSON.');
        assert(json[r'local_date'] != null, 'Required key "ActivityUpdate[local_date]" has a null value in JSON.');
        assert(json.containsKey(r'operation_id'), 'Required key "ActivityUpdate[operation_id]" is missing from JSON.');
        assert(json[r'operation_id'] != null, 'Required key "ActivityUpdate[operation_id]" has a null value in JSON.');
        assert(json.containsKey(r'provenance'), 'Required key "ActivityUpdate[provenance]" is missing from JSON.');
        assert(json[r'provenance'] != null, 'Required key "ActivityUpdate[provenance]" has a null value in JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "ActivityUpdate[timezone]" is missing from JSON.');
        assert(json[r'timezone'] != null, 'Required key "ActivityUpdate[timezone]" has a null value in JSON.');
        return true;
      }());

      return ActivityUpdate(
        expectedRevision: mapValueOfType<int>(json, r'expected_revision')!,
        food: FoodEntry.fromJson(json[r'food']),
        localDate: mapDateTime(json, r'local_date', r'')!,
        operationId: mapValueOfType<String>(json, r'operation_id')!,
        provenance: EntryProvenance.fromJson(json[r'provenance'])!,
        timezone: mapValueOfType<String>(json, r'timezone')!,
        transport: TransportEntry.fromJson(json[r'transport']),
      );
    }
    return null;
  }

  static List<ActivityUpdate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ActivityUpdate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ActivityUpdate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ActivityUpdate> mapFromJson(dynamic json) {
    final map = <String, ActivityUpdate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ActivityUpdate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ActivityUpdate-objects as value to a dart map
  static Map<String, List<ActivityUpdate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ActivityUpdate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ActivityUpdate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'expected_revision',
    'local_date',
    'operation_id',
    'provenance',
    'timezone',
  };
}

