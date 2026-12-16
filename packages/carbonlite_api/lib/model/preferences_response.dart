//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class PreferencesResponse {
  /// Returns a new [PreferencesResponse] instance.
  PreferencesResponse({
    required this.reminderEnabled,
    required this.reminderTime,
    required this.reminderWeekday,
    required this.revision,
    required this.theme,
    required this.updatedAt,
  });

  bool reminderEnabled;

  String? reminderTime;

  int? reminderWeekday;

  int revision;

  Theme theme;

  DateTime? updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is PreferencesResponse &&
    other.reminderEnabled == reminderEnabled &&
    other.reminderTime == reminderTime &&
    other.reminderWeekday == reminderWeekday &&
    other.revision == revision &&
    other.theme == theme &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (reminderEnabled.hashCode) +
    (reminderTime == null ? 0 : reminderTime!.hashCode) +
    (reminderWeekday == null ? 0 : reminderWeekday!.hashCode) +
    (revision.hashCode) +
    (theme.hashCode) +
    (updatedAt == null ? 0 : updatedAt!.hashCode);

  @override
  String toString() => 'PreferencesResponse[reminderEnabled=$reminderEnabled, reminderTime=$reminderTime, reminderWeekday=$reminderWeekday, revision=$revision, theme=$theme, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'reminder_enabled'] = this.reminderEnabled;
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
      json[r'revision'] = this.revision;
      json[r'theme'] = this.theme;
    if (this.updatedAt != null) {
      json[r'updated_at'] = this.updatedAt!.toUtc().toIso8601String();
    } else {
      json[r'updated_at'] = null;
    }
    return json;
  }

  /// Returns a new [PreferencesResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static PreferencesResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'reminder_enabled'), 'Required key "PreferencesResponse[reminder_enabled]" is missing from JSON.');
        assert(json[r'reminder_enabled'] != null, 'Required key "PreferencesResponse[reminder_enabled]" has a null value in JSON.');
        assert(json.containsKey(r'reminder_time'), 'Required key "PreferencesResponse[reminder_time]" is missing from JSON.');
        assert(json.containsKey(r'reminder_weekday'), 'Required key "PreferencesResponse[reminder_weekday]" is missing from JSON.');
        assert(json.containsKey(r'revision'), 'Required key "PreferencesResponse[revision]" is missing from JSON.');
        assert(json[r'revision'] != null, 'Required key "PreferencesResponse[revision]" has a null value in JSON.');
        assert(json.containsKey(r'theme'), 'Required key "PreferencesResponse[theme]" is missing from JSON.');
        assert(json[r'theme'] != null, 'Required key "PreferencesResponse[theme]" has a null value in JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "PreferencesResponse[updated_at]" is missing from JSON.');
        return true;
      }());

      return PreferencesResponse(
        reminderEnabled: mapValueOfType<bool>(json, r'reminder_enabled')!,
        reminderTime: mapValueOfType<String>(json, r'reminder_time'),
        reminderWeekday: mapValueOfType<int>(json, r'reminder_weekday'),
        revision: mapValueOfType<int>(json, r'revision')!,
        theme: Theme.fromJson(json[r'theme'])!,
        updatedAt: mapDateTime(json, r'updated_at', r''),
      );
    }
    return null;
  }

  static List<PreferencesResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <PreferencesResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = PreferencesResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, PreferencesResponse> mapFromJson(dynamic json) {
    final map = <String, PreferencesResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = PreferencesResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of PreferencesResponse-objects as value to a dart map
  static Map<String, List<PreferencesResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<PreferencesResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = PreferencesResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'reminder_enabled',
    'reminder_time',
    'reminder_weekday',
    'revision',
    'theme',
    'updated_at',
  };
}

