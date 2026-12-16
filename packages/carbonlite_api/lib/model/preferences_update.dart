//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PreferencesUpdate {
  /// Returns a new [PreferencesUpdate] instance.
  PreferencesUpdate({
    required this.expectedRevision,
    this.reminderEnabled,
    this.reminderTime,
    this.reminderWeekday,
    this.theme,
  });

  /// The revision that was read. 0 if nothing has been saved yet.
  ///
  /// Minimum value: 0
  int expectedRevision;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? reminderEnabled;

  String? reminderTime;

  /// ISO weekday, 1 = Monday
  ///
  /// Minimum value: 1
  /// Maximum value: 7
  int? reminderWeekday;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  Theme? theme;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PreferencesUpdate &&
    other.expectedRevision == expectedRevision &&
    other.reminderEnabled == reminderEnabled &&
    other.reminderTime == reminderTime &&
    other.reminderWeekday == reminderWeekday &&
    other.theme == theme;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (expectedRevision.hashCode) +
    (reminderEnabled == null ? 0 : reminderEnabled!.hashCode) +
    (reminderTime == null ? 0 : reminderTime!.hashCode) +
    (reminderWeekday == null ? 0 : reminderWeekday!.hashCode) +
    (theme == null ? 0 : theme!.hashCode);

  @override
  String toString() => 'PreferencesUpdate[expectedRevision=$expectedRevision, reminderEnabled=$reminderEnabled, reminderTime=$reminderTime, reminderWeekday=$reminderWeekday, theme=$theme]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'expected_revision'] = this.expectedRevision;
    if (this.reminderEnabled != null) {
      json[r'reminder_enabled'] = this.reminderEnabled;
    } else {
      json[r'reminder_enabled'] = null;
    }
    if (this.reminderTime != null) {
      json[r'reminder_time'] = this.reminderTime;
    } else {
      json[r'reminder_time'] = null;
    }
    if (this.reminderWeekday != null) {
      json[r'reminder_weekday'] = this.reminderWeekday;
    } else {
      json[r'reminder_weekday'] = null;
    }
    if (this.theme != null) {
      json[r'theme'] = this.theme;
    } else {
      json[r'theme'] = null;
    }
    return json;
  }

  /// Returns a new [PreferencesUpdate] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PreferencesUpdate? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'expected_revision'), 'Required key "PreferencesUpdate[expected_revision]" is missing from JSON.');
        assert(json[r'expected_revision'] != null, 'Required key "PreferencesUpdate[expected_revision]" has a null value in JSON.');
        return true;
      }());

      return PreferencesUpdate(
        expectedRevision: mapValueOfType<int>(json, r'expected_revision')!,
        reminderEnabled: mapValueOfType<bool>(json, r'reminder_enabled'),
        reminderTime: mapValueOfType<String>(json, r'reminder_time'),
        reminderWeekday: mapValueOfType<int>(json, r'reminder_weekday'),
        theme: Theme.fromJson(json[r'theme']),
      );
    }
    return null;
  }

  static List<PreferencesUpdate> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PreferencesUpdate>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PreferencesUpdate.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PreferencesUpdate> mapFromJson(dynamic json) {
    final map = <String, PreferencesUpdate>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PreferencesUpdate.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PreferencesUpdate-objects as value to a dart map
  static Map<String, List<PreferencesUpdate>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PreferencesUpdate>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PreferencesUpdate.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'expected_revision',
  };
}

