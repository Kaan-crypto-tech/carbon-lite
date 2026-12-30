//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CabinClass {
  /// Returns a new [CabinClass] instance.
  CabinClass({
    required this.calculable,
    required this.domestic,
    required this.key,
    required this.name,
  });

  bool calculable;

  /// Offered on flights within one country.
  bool domestic;

  String key;

  LocalizedName name;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CabinClass &&
    other.calculable == calculable &&
    other.domestic == domestic &&
    other.key == key &&
    other.name == name;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (calculable.hashCode) +
    (domestic.hashCode) +
    (key.hashCode) +
    (name.hashCode);

  @override
  String toString() => 'CabinClass[calculable=$calculable, domestic=$domestic, key=$key, name=$name]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'calculable'] = this.calculable;
      json[r'domestic'] = this.domestic;
      json[r'key'] = this.key;
      json[r'name'] = this.name;
    return json;
  }

  /// Returns a new [CabinClass] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CabinClass? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'calculable'), 'Required key "CabinClass[calculable]" is missing from JSON.');
        assert(json[r'calculable'] != null, 'Required key "CabinClass[calculable]" has a null value in JSON.');
        assert(json.containsKey(r'domestic'), 'Required key "CabinClass[domestic]" is missing from JSON.');
        assert(json[r'domestic'] != null, 'Required key "CabinClass[domestic]" has a null value in JSON.');
        assert(json.containsKey(r'key'), 'Required key "CabinClass[key]" is missing from JSON.');
        assert(json[r'key'] != null, 'Required key "CabinClass[key]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "CabinClass[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "CabinClass[name]" has a null value in JSON.');
        return true;
      }());

      return CabinClass(
        calculable: mapValueOfType<bool>(json, r'calculable')!,
        domestic: mapValueOfType<bool>(json, r'domestic')!,
        key: mapValueOfType<String>(json, r'key')!,
        name: LocalizedName.fromJson(json[r'name'])!,
      );
    }
    return null;
  }

  static List<CabinClass> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CabinClass>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CabinClass.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CabinClass> mapFromJson(dynamic json) {
    final map = <String, CabinClass>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CabinClass.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CabinClass-objects as value to a dart map
  static Map<String, List<CabinClass>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CabinClass>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CabinClass.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'calculable',
    'domestic',
    'key',
    'name',
  };
}

