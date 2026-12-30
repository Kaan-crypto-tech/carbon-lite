//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FlightEntry {
  /// Returns a new [FlightEntry] instance.
  FlightEntry({
    required this.cabin,
    required this.destination,
    required this.origin,
  });

  String cabin;

  String destination;

  String origin;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FlightEntry &&
    other.cabin == cabin &&
    other.destination == destination &&
    other.origin == origin;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (cabin.hashCode) +
    (destination.hashCode) +
    (origin.hashCode);

  @override
  String toString() => 'FlightEntry[cabin=$cabin, destination=$destination, origin=$origin]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'cabin'] = this.cabin;
      json[r'destination'] = this.destination;
      json[r'origin'] = this.origin;
    return json;
  }

  /// Returns a new [FlightEntry] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlightEntry? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'cabin'), 'Required key "FlightEntry[cabin]" is missing from JSON.');
        assert(json[r'cabin'] != null, 'Required key "FlightEntry[cabin]" has a null value in JSON.');
        assert(json.containsKey(r'destination'), 'Required key "FlightEntry[destination]" is missing from JSON.');
        assert(json[r'destination'] != null, 'Required key "FlightEntry[destination]" has a null value in JSON.');
        assert(json.containsKey(r'origin'), 'Required key "FlightEntry[origin]" is missing from JSON.');
        assert(json[r'origin'] != null, 'Required key "FlightEntry[origin]" has a null value in JSON.');
        return true;
      }());

      return FlightEntry(
        cabin: mapValueOfType<String>(json, r'cabin')!,
        destination: mapValueOfType<String>(json, r'destination')!,
        origin: mapValueOfType<String>(json, r'origin')!,
      );
    }
    return null;
  }

  static List<FlightEntry> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlightEntry>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlightEntry.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlightEntry> mapFromJson(dynamic json) {
    final map = <String, FlightEntry>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlightEntry.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlightEntry-objects as value to a dart map
  static Map<String, List<FlightEntry>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FlightEntry>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlightEntry.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'cabin',
    'destination',
    'origin',
  };
}

