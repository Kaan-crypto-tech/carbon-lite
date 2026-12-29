//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SourceReference {
  /// Returns a new [SourceReference] instance.
  SourceReference({
    required this.geography,
    required this.referenceYear,
    required this.source_,
  });

  String geography;

  int referenceYear;

  String source_;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SourceReference &&
    other.geography == geography &&
    other.referenceYear == referenceYear &&
    other.source_ == source_;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (geography.hashCode) +
    (referenceYear.hashCode) +
    (source_.hashCode);

  @override
  String toString() => 'SourceReference[geography=$geography, referenceYear=$referenceYear, source_=$source_]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'geography'] = this.geography;
      json[r'reference_year'] = this.referenceYear;
      json[r'source'] = this.source_;
    return json;
  }

  /// Returns a new [SourceReference] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SourceReference? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'geography'), 'Required key "SourceReference[geography]" is missing from JSON.');
        assert(json[r'geography'] != null, 'Required key "SourceReference[geography]" has a null value in JSON.');
        assert(json.containsKey(r'reference_year'), 'Required key "SourceReference[reference_year]" is missing from JSON.');
        assert(json[r'reference_year'] != null, 'Required key "SourceReference[reference_year]" has a null value in JSON.');
        assert(json.containsKey(r'source'), 'Required key "SourceReference[source]" is missing from JSON.');
        assert(json[r'source'] != null, 'Required key "SourceReference[source]" has a null value in JSON.');
        return true;
      }());

      return SourceReference(
        geography: mapValueOfType<String>(json, r'geography')!,
        referenceYear: mapValueOfType<int>(json, r'reference_year')!,
        source_: mapValueOfType<String>(json, r'source')!,
      );
    }
    return null;
  }

  static List<SourceReference> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SourceReference>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SourceReference.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SourceReference> mapFromJson(dynamic json) {
    final map = <String, SourceReference>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SourceReference.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SourceReference-objects as value to a dart map
  static Map<String, List<SourceReference>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SourceReference>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SourceReference.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'geography',
    'reference_year',
    'source',
  };
}

