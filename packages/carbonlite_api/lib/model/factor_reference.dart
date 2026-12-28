//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class FactorReference {
  /// Returns a new [FactorReference] instance.
  FactorReference({
    required this.geography,
    required this.key,
    required this.limitations,
    required this.referenceYear,
    required this.source_,
    required this.version,
  });

  String geography;

  String key;

  String limitations;

  int referenceYear;

  String source_;

  int version;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FactorReference &&
    other.geography == geography &&
    other.key == key &&
    other.limitations == limitations &&
    other.referenceYear == referenceYear &&
    other.source_ == source_ &&
    other.version == version;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (geography.hashCode) +
    (key.hashCode) +
    (limitations.hashCode) +
    (referenceYear.hashCode) +
    (source_.hashCode) +
    (version.hashCode);

  @override
  String toString() => 'FactorReference[geography=$geography, key=$key, limitations=$limitations, referenceYear=$referenceYear, source_=$source_, version=$version]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'geography'] = this.geography;
      json[r'key'] = this.key;
      json[r'limitations'] = this.limitations;
      json[r'reference_year'] = this.referenceYear;
      json[r'source'] = this.source_;
      json[r'version'] = this.version;
    return json;
  }

  /// Returns a new [FactorReference] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FactorReference? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'geography'), 'Required key "FactorReference[geography]" is missing from JSON.');
        assert(json[r'geography'] != null, 'Required key "FactorReference[geography]" has a null value in JSON.');
        assert(json.containsKey(r'key'), 'Required key "FactorReference[key]" is missing from JSON.');
        assert(json[r'key'] != null, 'Required key "FactorReference[key]" has a null value in JSON.');
        assert(json.containsKey(r'limitations'), 'Required key "FactorReference[limitations]" is missing from JSON.');
        assert(json[r'limitations'] != null, 'Required key "FactorReference[limitations]" has a null value in JSON.');
        assert(json.containsKey(r'reference_year'), 'Required key "FactorReference[reference_year]" is missing from JSON.');
        assert(json[r'reference_year'] != null, 'Required key "FactorReference[reference_year]" has a null value in JSON.');
        assert(json.containsKey(r'source'), 'Required key "FactorReference[source]" is missing from JSON.');
        assert(json[r'source'] != null, 'Required key "FactorReference[source]" has a null value in JSON.');
        assert(json.containsKey(r'version'), 'Required key "FactorReference[version]" is missing from JSON.');
        assert(json[r'version'] != null, 'Required key "FactorReference[version]" has a null value in JSON.');
        return true;
      }());

      return FactorReference(
        geography: mapValueOfType<String>(json, r'geography')!,
        key: mapValueOfType<String>(json, r'key')!,
        limitations: mapValueOfType<String>(json, r'limitations')!,
        referenceYear: mapValueOfType<int>(json, r'reference_year')!,
        source_: mapValueOfType<String>(json, r'source')!,
        version: mapValueOfType<int>(json, r'version')!,
      );
    }
    return null;
  }

  static List<FactorReference> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FactorReference>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FactorReference.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FactorReference> mapFromJson(dynamic json) {
    final map = <String, FactorReference>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FactorReference.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FactorReference-objects as value to a dart map
  static Map<String, List<FactorReference>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FactorReference>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FactorReference.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'geography',
    'key',
    'limitations',
    'reference_year',
    'source',
    'version',
  };
}

