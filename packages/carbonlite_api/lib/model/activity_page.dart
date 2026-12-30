//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ActivityPage {
  /// Returns a new [ActivityPage] instance.
  ActivityPage({
    this.items = const [],
    required this.nextCursor,
  });

  List<ActivityResponse> items;

  /// Pass it back with the same filter for the next page. Null: the end.
  String? nextCursor;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ActivityPage &&
    _deepEquality.equals(other.items, items) &&
    other.nextCursor == nextCursor;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (items.hashCode) +
    (nextCursor == null ? 0 : nextCursor!.hashCode);

  @override
  String toString() => 'ActivityPage[items=$items, nextCursor=$nextCursor]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'items'] = this.items;
    if (this.nextCursor != null) {
      json[r'next_cursor'] = this.nextCursor;
    } else {
      json[r'next_cursor'] = null;
    }
    return json;
  }

  /// Returns a new [ActivityPage] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ActivityPage? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'items'), 'Required key "ActivityPage[items]" is missing from JSON.');
        assert(json[r'items'] != null, 'Required key "ActivityPage[items]" has a null value in JSON.');
        assert(json.containsKey(r'next_cursor'), 'Required key "ActivityPage[next_cursor]" is missing from JSON.');
        return true;
      }());

      return ActivityPage(
        items: ActivityResponse.listFromJson(json[r'items']),
        nextCursor: mapValueOfType<String>(json, r'next_cursor'),
      );
    }
    return null;
  }

  static List<ActivityPage> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ActivityPage>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ActivityPage.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ActivityPage> mapFromJson(dynamic json) {
    final map = <String, ActivityPage>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ActivityPage.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ActivityPage-objects as value to a dart map
  static Map<String, List<ActivityPage>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ActivityPage>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ActivityPage.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'items',
    'next_cursor',
  };
}

