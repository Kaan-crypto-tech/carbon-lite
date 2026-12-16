//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ConsentDocument {
  /// Returns a new [ConsentDocument] instance.
  ConsentDocument({
    required this.body,
    required this.id,
    required this.locale,
    required this.version,
  });

  String body;

  String id;

  Language locale;

  int version;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ConsentDocument &&
    other.body == body &&
    other.id == id &&
    other.locale == locale &&
    other.version == version;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (body.hashCode) +
    (id.hashCode) +
    (locale.hashCode) +
    (version.hashCode);

  @override
  String toString() => 'ConsentDocument[body=$body, id=$id, locale=$locale, version=$version]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'body'] = this.body;
      json[r'id'] = this.id;
      json[r'locale'] = this.locale;
      json[r'version'] = this.version;
    return json;
  }

  /// Returns a new [ConsentDocument] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ConsentDocument? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'body'), 'Required key "ConsentDocument[body]" is missing from JSON.');
        assert(json[r'body'] != null, 'Required key "ConsentDocument[body]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "ConsentDocument[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "ConsentDocument[id]" has a null value in JSON.');
        assert(json.containsKey(r'locale'), 'Required key "ConsentDocument[locale]" is missing from JSON.');
        assert(json[r'locale'] != null, 'Required key "ConsentDocument[locale]" has a null value in JSON.');
        assert(json.containsKey(r'version'), 'Required key "ConsentDocument[version]" is missing from JSON.');
        assert(json[r'version'] != null, 'Required key "ConsentDocument[version]" has a null value in JSON.');
        return true;
      }());

      return ConsentDocument(
        body: mapValueOfType<String>(json, r'body')!,
        id: mapValueOfType<String>(json, r'id')!,
        locale: Language.fromJson(json[r'locale'])!,
        version: mapValueOfType<int>(json, r'version')!,
      );
    }
    return null;
  }

  static List<ConsentDocument> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ConsentDocument>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ConsentDocument.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ConsentDocument> mapFromJson(dynamic json) {
    final map = <String, ConsentDocument>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ConsentDocument.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ConsentDocument-objects as value to a dart map
  static Map<String, List<ConsentDocument>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ConsentDocument>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ConsentDocument.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'body',
    'id',
    'locale',
    'version',
  };
}

