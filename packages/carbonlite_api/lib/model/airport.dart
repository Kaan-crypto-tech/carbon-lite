//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Airport {
  /// Returns a new [Airport] instance.
  Airport({
    required this.city,
    required this.countryCode,
    required this.iata,
    required this.name,
    required this.region,
  });

  String? city;

  String countryCode;

  String iata;

  String name;

  String? region;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Airport &&
    other.city == city &&
    other.countryCode == countryCode &&
    other.iata == iata &&
    other.name == name &&
    other.region == region;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (city == null ? 0 : city!.hashCode) +
    (countryCode.hashCode) +
    (iata.hashCode) +
    (name.hashCode) +
    (region == null ? 0 : region!.hashCode);

  @override
  String toString() => 'Airport[city=$city, countryCode=$countryCode, iata=$iata, name=$name, region=$region]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.city != null) {
      json[r'city'] = this.city;
    } else {
      json[r'city'] = null;
    }
      json[r'country_code'] = this.countryCode;
      json[r'iata'] = this.iata;
      json[r'name'] = this.name;
    if (this.region != null) {
      json[r'region'] = this.region;
    } else {
      json[r'region'] = null;
    }
    return json;
  }

  /// Returns a new [Airport] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Airport? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'city'), 'Required key "Airport[city]" is missing from JSON.');
        assert(json.containsKey(r'country_code'), 'Required key "Airport[country_code]" is missing from JSON.');
        assert(json[r'country_code'] != null, 'Required key "Airport[country_code]" has a null value in JSON.');
        assert(json.containsKey(r'iata'), 'Required key "Airport[iata]" is missing from JSON.');
        assert(json[r'iata'] != null, 'Required key "Airport[iata]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "Airport[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "Airport[name]" has a null value in JSON.');
        assert(json.containsKey(r'region'), 'Required key "Airport[region]" is missing from JSON.');
        return true;
      }());

      return Airport(
        city: mapValueOfType<String>(json, r'city'),
        countryCode: mapValueOfType<String>(json, r'country_code')!,
        iata: mapValueOfType<String>(json, r'iata')!,
        name: mapValueOfType<String>(json, r'name')!,
        region: mapValueOfType<String>(json, r'region'),
      );
    }
    return null;
  }

  static List<Airport> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Airport>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Airport.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Airport> mapFromJson(dynamic json) {
    final map = <String, Airport>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Airport.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Airport-objects as value to a dart map
  static Map<String, List<Airport>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Airport>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Airport.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'city',
    'country_code',
    'iata',
    'name',
    'region',
  };
}

