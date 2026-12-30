//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FlightResponse {
  /// Returns a new [FlightResponse] instance.
  FlightResponse({
    required this.cabin,
    required this.destination,
    required this.origin,
  });

  String cabin;

  Airport destination;

  Airport origin;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FlightResponse &&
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
  String toString() => 'FlightResponse[cabin=$cabin, destination=$destination, origin=$origin]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'cabin'] = this.cabin;
      json[r'destination'] = this.destination;
      json[r'origin'] = this.origin;
    return json;
  }

  /// Returns a new [FlightResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlightResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'cabin'), 'Required key "FlightResponse[cabin]" is missing from JSON.');
        assert(json[r'cabin'] != null, 'Required key "FlightResponse[cabin]" has a null value in JSON.');
        assert(json.containsKey(r'destination'), 'Required key "FlightResponse[destination]" is missing from JSON.');
        assert(json[r'destination'] != null, 'Required key "FlightResponse[destination]" has a null value in JSON.');
        assert(json.containsKey(r'origin'), 'Required key "FlightResponse[origin]" is missing from JSON.');
        assert(json[r'origin'] != null, 'Required key "FlightResponse[origin]" has a null value in JSON.');
        return true;
      }());

      return FlightResponse(
        cabin: mapValueOfType<String>(json, r'cabin')!,
        destination: Airport.fromJson(json[r'destination'])!,
        origin: Airport.fromJson(json[r'origin'])!,
      );
    }
    return null;
  }

  static List<FlightResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlightResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlightResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlightResponse> mapFromJson(dynamic json) {
    final map = <String, FlightResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlightResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlightResponse-objects as value to a dart map
  static Map<String, List<FlightResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FlightResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlightResponse.listFromJson(entry.value, growable: growable,);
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

