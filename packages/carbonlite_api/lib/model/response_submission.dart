//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ResponseSubmission {
  /// Returns a new [ResponseSubmission] instance.
  ResponseSubmission({
    this.answers = const [],
    required this.definitionId,
  });

  List<Answer> answers;

  String definitionId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ResponseSubmission &&
    _deepEquality.equals(other.answers, answers) &&
    other.definitionId == definitionId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (answers.hashCode) +
    (definitionId.hashCode);

  @override
  String toString() => 'ResponseSubmission[answers=$answers, definitionId=$definitionId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'answers'] = this.answers;
      json[r'definition_id'] = this.definitionId;
    return json;
  }

  /// Returns a new [ResponseSubmission] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ResponseSubmission? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'answers'), 'Required key "ResponseSubmission[answers]" is missing from JSON.');
        assert(json[r'answers'] != null, 'Required key "ResponseSubmission[answers]" has a null value in JSON.');
        assert(json.containsKey(r'definition_id'), 'Required key "ResponseSubmission[definition_id]" is missing from JSON.');
        assert(json[r'definition_id'] != null, 'Required key "ResponseSubmission[definition_id]" has a null value in JSON.');
        return true;
      }());

      return ResponseSubmission(
        answers: Answer.listFromJson(json[r'answers']),
        definitionId: mapValueOfType<String>(json, r'definition_id')!,
      );
    }
    return null;
  }

  static List<ResponseSubmission> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ResponseSubmission>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ResponseSubmission.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ResponseSubmission> mapFromJson(dynamic json) {
    final map = <String, ResponseSubmission>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ResponseSubmission.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ResponseSubmission-objects as value to a dart map
  static Map<String, List<ResponseSubmission>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ResponseSubmission>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ResponseSubmission.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'answers',
    'definition_id',
  };
}

