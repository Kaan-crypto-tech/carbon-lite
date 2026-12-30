//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class TransportCatalog {
  /// Returns a new [TransportCatalog] instance.
  TransportCatalog({
    this.cabins = const [],
    this.modes = const [],
  });

  List<CabinClass> cabins;

  List<TransportMode> modes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TransportCatalog &&
    _deepEquality.equals(other.cabins, cabins) &&
    _deepEquality.equals(other.modes, modes);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (cabins.hashCode) +
    (modes.hashCode);

  @override
  String toString() => 'TransportCatalog[cabins=$cabins, modes=$modes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'cabins'] = this.cabins;
      json[r'modes'] = this.modes;
    return json;
  }

  /// Returns a new [TransportCatalog] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TransportCatalog? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'cabins'), 'Required key "TransportCatalog[cabins]" is missing from JSON.');
        assert(json[r'cabins'] != null, 'Required key "TransportCatalog[cabins]" has a null value in JSON.');
        assert(json.containsKey(r'modes'), 'Required key "TransportCatalog[modes]" is missing from JSON.');
        assert(json[r'modes'] != null, 'Required key "TransportCatalog[modes]" has a null value in JSON.');
        return true;
      }());

      return TransportCatalog(
        cabins: CabinClass.listFromJson(json[r'cabins']),
        modes: TransportMode.listFromJson(json[r'modes']),
      );
    }
    return null;
  }

  static List<TransportCatalog> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TransportCatalog>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TransportCatalog.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TransportCatalog> mapFromJson(dynamic json) {
    final map = <String, TransportCatalog>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TransportCatalog.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TransportCatalog-objects as value to a dart map
  static Map<String, List<TransportCatalog>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TransportCatalog>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TransportCatalog.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'cabins',
    'modes',
  };
}

