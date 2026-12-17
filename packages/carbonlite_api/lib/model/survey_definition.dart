//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SurveyDefinition {
  /// Returns a new [SurveyDefinition] instance.
  SurveyDefinition({
    required this.id,
    required this.publishedAt,
    this.sections = const [],
    required this.surveyKey,
    required this.version,
  });

  String id;

  DateTime publishedAt;

  List<Section> sections;

  String surveyKey;

  /// Minimum value: 1
  int version;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SurveyDefinition &&
    other.id == id &&
    other.publishedAt == publishedAt &&
    _deepEquality.equals(other.sections, sections) &&
    other.surveyKey == surveyKey &&
    other.version == version;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (publishedAt.hashCode) +
    (sections.hashCode) +
    (surveyKey.hashCode) +
    (version.hashCode);

  @override
  String toString() => 'SurveyDefinition[id=$id, publishedAt=$publishedAt, sections=$sections, surveyKey=$surveyKey, version=$version]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'published_at'] = this.publishedAt.toUtc().toIso8601String();
      json[r'sections'] = this.sections;
      json[r'survey_key'] = this.surveyKey;
      json[r'version'] = this.version;
    return json;
  }

  /// Returns a new [SurveyDefinition] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SurveyDefinition? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "SurveyDefinition[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "SurveyDefinition[id]" has a null value in JSON.');
        assert(json.containsKey(r'published_at'), 'Required key "SurveyDefinition[published_at]" is missing from JSON.');
        assert(json[r'published_at'] != null, 'Required key "SurveyDefinition[published_at]" has a null value in JSON.');
        assert(json.containsKey(r'sections'), 'Required key "SurveyDefinition[sections]" is missing from JSON.');
        assert(json[r'sections'] != null, 'Required key "SurveyDefinition[sections]" has a null value in JSON.');
        assert(json.containsKey(r'survey_key'), 'Required key "SurveyDefinition[survey_key]" is missing from JSON.');
        assert(json[r'survey_key'] != null, 'Required key "SurveyDefinition[survey_key]" has a null value in JSON.');
        assert(json.containsKey(r'version'), 'Required key "SurveyDefinition[version]" is missing from JSON.');
        assert(json[r'version'] != null, 'Required key "SurveyDefinition[version]" has a null value in JSON.');
        return true;
      }());

      return SurveyDefinition(
        id: mapValueOfType<String>(json, r'id')!,
        publishedAt: mapDateTime(json, r'published_at', r'')!,
        sections: Section.listFromJson(json[r'sections']),
        surveyKey: mapValueOfType<String>(json, r'survey_key')!,
        version: mapValueOfType<int>(json, r'version')!,
      );
    }
    return null;
  }

  static List<SurveyDefinition> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SurveyDefinition>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SurveyDefinition.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SurveyDefinition> mapFromJson(dynamic json) {
    final map = <String, SurveyDefinition>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SurveyDefinition.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SurveyDefinition-objects as value to a dart map
  static Map<String, List<SurveyDefinition>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SurveyDefinition>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SurveyDefinition.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'published_at',
    'sections',
    'survey_key',
    'version',
  };
}

