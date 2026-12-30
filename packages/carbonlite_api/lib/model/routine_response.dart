//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class RoutineResponse {
  /// Returns a new [RoutineResponse] instance.
  RoutineResponse({
    required this.category,
    required this.createdAt,
    required this.food,
    required this.id,
    required this.name,
    required this.provenance,
    required this.revision,
    required this.transport,
    required this.updatedAt,
    this.weekdays = const [],
  });

  Category category;

  DateTime createdAt;

  FoodEntry? food;

  String id;

  String name;

  EntryProvenance provenance;

  int revision;

  RoutineTransport? transport;

  DateTime updatedAt;

  List<int> weekdays;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RoutineResponse &&
    other.category == category &&
    other.createdAt == createdAt &&
    other.food == food &&
    other.id == id &&
    other.name == name &&
    other.provenance == provenance &&
    other.revision == revision &&
    other.transport == transport &&
    other.updatedAt == updatedAt &&
    _deepEquality.equals(other.weekdays, weekdays);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (category.hashCode) +
    (createdAt.hashCode) +
    (food == null ? 0 : food!.hashCode) +
    (id.hashCode) +
    (name.hashCode) +
    (provenance.hashCode) +
    (revision.hashCode) +
    (transport == null ? 0 : transport!.hashCode) +
    (updatedAt.hashCode) +
    (weekdays.hashCode);

  @override
  String toString() => 'RoutineResponse[category=$category, createdAt=$createdAt, food=$food, id=$id, name=$name, provenance=$provenance, revision=$revision, transport=$transport, updatedAt=$updatedAt, weekdays=$weekdays]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'category'] = this.category;
      json[r'created_at'] = this.createdAt.toUtc().toIso8601String();
    if (this.food != null) {
      json[r'food'] = this.food;
    } else {
      json[r'food'] = null;
    }
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'provenance'] = this.provenance;
      json[r'revision'] = this.revision;
    if (this.transport != null) {
      json[r'transport'] = this.transport;
    } else {
      json[r'transport'] = null;
    }
      json[r'updated_at'] = this.updatedAt.toUtc().toIso8601String();
      json[r'weekdays'] = this.weekdays;
    return json;
  }

  /// Returns a new [RoutineResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RoutineResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'category'), 'Required key "RoutineResponse[category]" is missing from JSON.');
        assert(json[r'category'] != null, 'Required key "RoutineResponse[category]" has a null value in JSON.');
        assert(json.containsKey(r'created_at'), 'Required key "RoutineResponse[created_at]" is missing from JSON.');
        assert(json[r'created_at'] != null, 'Required key "RoutineResponse[created_at]" has a null value in JSON.');
        assert(json.containsKey(r'food'), 'Required key "RoutineResponse[food]" is missing from JSON.');
        assert(json.containsKey(r'id'), 'Required key "RoutineResponse[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "RoutineResponse[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "RoutineResponse[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "RoutineResponse[name]" has a null value in JSON.');
        assert(json.containsKey(r'provenance'), 'Required key "RoutineResponse[provenance]" is missing from JSON.');
        assert(json[r'provenance'] != null, 'Required key "RoutineResponse[provenance]" has a null value in JSON.');
        assert(json.containsKey(r'revision'), 'Required key "RoutineResponse[revision]" is missing from JSON.');
        assert(json[r'revision'] != null, 'Required key "RoutineResponse[revision]" has a null value in JSON.');
        assert(json.containsKey(r'transport'), 'Required key "RoutineResponse[transport]" is missing from JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "RoutineResponse[updated_at]" is missing from JSON.');
        assert(json[r'updated_at'] != null, 'Required key "RoutineResponse[updated_at]" has a null value in JSON.');
        assert(json.containsKey(r'weekdays'), 'Required key "RoutineResponse[weekdays]" is missing from JSON.');
        assert(json[r'weekdays'] != null, 'Required key "RoutineResponse[weekdays]" has a null value in JSON.');
        return true;
      }());

      return RoutineResponse(
        category: Category.fromJson(json[r'category'])!,
        createdAt: mapDateTime(json, r'created_at', r'')!,
        food: FoodEntry.fromJson(json[r'food']),
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        provenance: EntryProvenance.fromJson(json[r'provenance'])!,
        revision: mapValueOfType<int>(json, r'revision')!,
        transport: RoutineTransport.fromJson(json[r'transport']),
        updatedAt: mapDateTime(json, r'updated_at', r'')!,
        weekdays: json[r'weekdays'] is Iterable
            ? (json[r'weekdays'] as Iterable).cast<int>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<RoutineResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RoutineResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RoutineResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RoutineResponse> mapFromJson(dynamic json) {
    final map = <String, RoutineResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RoutineResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RoutineResponse-objects as value to a dart map
  static Map<String, List<RoutineResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RoutineResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RoutineResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'category',
    'created_at',
    'food',
    'id',
    'name',
    'provenance',
    'revision',
    'transport',
    'updated_at',
    'weekdays',
  };
}

