//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class SurveyResponse {
  /// Returns a new [SurveyResponse] instance.
  SurveyResponse({
    this.answers = const [],
    required this.definitionId,
    required this.id,
    required this.submittedAt,
    required this.surveyKey,
    required this.version,
  });

  List<Answer> answers;

  String definitionId;

  String id;

  DateTime submittedAt;

  String surveyKey;

  int version;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SurveyResponse &&
    _deepEquality.equals(other.answers, answers) &&
    other.definitionId == definitionId &&
    other.id == id &&
    other.submittedAt == submittedAt &&
    other.surveyKey == surveyKey &&
    other.version == version;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (answers.hashCode) +
    (definitionId.hashCode) +
    (id.hashCode) +
    (submittedAt.hashCode) +
    (surveyKey.hashCode) +
    (version.hashCode);

  @override
  String toString() => 'SurveyResponse[answers=$answers, definitionId=$definitionId, id=$id, submittedAt=$submittedAt, surveyKey=$surveyKey, version=$version]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'answers'] = this.answers;
      json[r'definition_id'] = this.definitionId;
      json[r'id'] = this.id;
      json[r'submitted_at'] = this.submittedAt.toUtc().toIso8601String();
      json[r'survey_key'] = this.surveyKey;
      json[r'version'] = this.version;
    return json;
  }

  /// Returns a new [SurveyResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SurveyResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'answers'), 'Required key "SurveyResponse[answers]" is missing from JSON.');
        assert(json[r'answers'] != null, 'Required key "SurveyResponse[answers]" has a null value in JSON.');
        assert(json.containsKey(r'definition_id'), 'Required key "SurveyResponse[definition_id]" is missing from JSON.');
        assert(json[r'definition_id'] != null, 'Required key "SurveyResponse[definition_id]" has a null value in JSON.');
        assert(json.containsKey(r'id'), 'Required key "SurveyResponse[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "SurveyResponse[id]" has a null value in JSON.');
        assert(json.containsKey(r'submitted_at'), 'Required key "SurveyResponse[submitted_at]" is missing from JSON.');
        assert(json[r'submitted_at'] != null, 'Required key "SurveyResponse[submitted_at]" has a null value in JSON.');
        assert(json.containsKey(r'survey_key'), 'Required key "SurveyResponse[survey_key]" is missing from JSON.');
        assert(json[r'survey_key'] != null, 'Required key "SurveyResponse[survey_key]" has a null value in JSON.');
        assert(json.containsKey(r'version'), 'Required key "SurveyResponse[version]" is missing from JSON.');
        assert(json[r'version'] != null, 'Required key "SurveyResponse[version]" has a null value in JSON.');
        return true;
      }());

      return SurveyResponse(
        answers: Answer.listFromJson(json[r'answers']),
        definitionId: mapValueOfType<String>(json, r'definition_id')!,
        id: mapValueOfType<String>(json, r'id')!,
        submittedAt: mapDateTime(json, r'submitted_at', r'')!,
        surveyKey: mapValueOfType<String>(json, r'survey_key')!,
        version: mapValueOfType<int>(json, r'version')!,
      );
    }
    return null;
  }

  static List<SurveyResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SurveyResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SurveyResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SurveyResponse> mapFromJson(dynamic json) {
    final map = <String, SurveyResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SurveyResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SurveyResponse-objects as value to a dart map
  static Map<String, List<SurveyResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SurveyResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SurveyResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'answers',
    'definition_id',
    'id',
    'submitted_at',
    'survey_key',
    'version',
  };
}

