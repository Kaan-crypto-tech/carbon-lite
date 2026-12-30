//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class RoutineUpdate {
  /// Returns a new [RoutineUpdate] instance.
  RoutineUpdate({
    required this.expectedRevision,
    this.food,
    required this.name,
    required this.operationId,
    required this.provenance,
    this.transport,
    this.weekdays = const [],
  });

  /// Minimum value: 1
  int expectedRevision;

  FoodEntry? food;

  String name;

  /// New for every change. Repeat it unchanged when retrying the same request.
  String operationId;

  EntryProvenance provenance;

  TransportEntry? transport;

  /// ISO weekdays to suggest it on, 1 = Monday. Empty: only a favourite.
  List<int> weekdays;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RoutineUpdate &&
    other.expectedRevision == expectedRevision &&
    other.food == food &&
    other.name == name &&
    other.operationId == operationId &&
    other.provenance == provenance &&
    other.transport == transport &&
    _deepEquality.equals(other.weekdays, weekdays);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (expectedRevision.hashCode) +
    (food == null ? 0 : food!.hashCode) +
    (name.hashCode) +
    (operationId.hashCode) +
    (provenance.hashCode) +
    (transport == null ? 0 : transport!.hashCode) +
    (weekdays.hashCode);

  @override
  String toString() => 'RoutineUpdate[expectedRevision=$expectedRevision, food=$food, name=$name, operationId=$operationId, provenance=$provenance, transport=$transport, weekdays=$weekdays]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'expected_revision'] = this.expectedRevision;
    if (this.food != null) {
      json[r'food'] = this.food;
    } else {
      json[r'food'] = null;
    }
      json[r'name'] = this.name;
      json[r'operation_id'] = this.operationId;
      json[r'provenance'] = this.provenance;
    if (this.transport != null) {
      json[r'transport'] = this.transport;
    } else {
      json[r'transport'] = null;
    }
      json[r'weekdays'] = this.weekdays;
    return json;
  }

  /// Returns a new [RoutineUpdate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RoutineUpdate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'expected_revision'), 'Required key "RoutineUpdate[expected_revision]" is missing from JSON.');
        assert(json[r'expected_revision'] != null, 'Required key "RoutineUpdate[expected_revision]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "RoutineUpdate[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "RoutineUpdate[name]" has a null value in JSON.');
        assert(json.containsKey(r'operation_id'), 'Required key "RoutineUpdate[operation_id]" is missing from JSON.');
        assert(json[r'operation_id'] != null, 'Required key "RoutineUpdate[operation_id]" has a null value in JSON.');
        assert(json.containsKey(r'provenance'), 'Required key "RoutineUpdate[provenance]" is missing from JSON.');
        assert(json[r'provenance'] != null, 'Required key "RoutineUpdate[provenance]" has a null value in JSON.');
        assert(json.containsKey(r'weekdays'), 'Required key "RoutineUpdate[weekdays]" is missing from JSON.');
        assert(json[r'weekdays'] != null, 'Required key "RoutineUpdate[weekdays]" has a null value in JSON.');
        return true;
      }());

      return RoutineUpdate(
        expectedRevision: mapValueOfType<int>(json, r'expected_revision')!,
        food: FoodEntry.fromJson(json[r'food']),
        name: mapValueOfType<String>(json, r'name')!,
        operationId: mapValueOfType<String>(json, r'operation_id')!,
        provenance: EntryProvenance.fromJson(json[r'provenance'])!,
        transport: TransportEntry.fromJson(json[r'transport']),
        weekdays: json[r'weekdays'] is Iterable
            ? (json[r'weekdays'] as Iterable).cast<int>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<RoutineUpdate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RoutineUpdate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RoutineUpdate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RoutineUpdate> mapFromJson(dynamic json) {
    final map = <String, RoutineUpdate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RoutineUpdate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RoutineUpdate-objects as value to a dart map
  static Map<String, List<RoutineUpdate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RoutineUpdate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RoutineUpdate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'expected_revision',
    'name',
    'operation_id',
    'provenance',
    'weekdays',
  };
}

