//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class RoutineList {
  /// Returns a new [RoutineList] instance.
  RoutineList({
    this.items = const [],
  });

  List<RoutineResponse> items;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RoutineList &&
    _deepEquality.equals(other.items, items);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode);

  @override
  String toString() => 'RoutineList[items=$items]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
    return json;
  }

  /// Returns a new [RoutineList] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RoutineList? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'items'), 'Required key "RoutineList[items]" is missing from JSON.');
        assert(json[r'items'] != null, 'Required key "RoutineList[items]" has a null value in JSON.');
        return true;
      }());

      return RoutineList(
        items: RoutineResponse.listFromJson(json[r'items']),
      );
    }
    return null;
  }

  static List<RoutineList> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RoutineList>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RoutineList.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RoutineList> mapFromJson(dynamic json) {
    final map = <String, RoutineList>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RoutineList.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RoutineList-objects as value to a dart map
  static Map<String, List<RoutineList>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RoutineList>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RoutineList.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
  };
}

