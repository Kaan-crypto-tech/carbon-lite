//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Section {
  /// Returns a new [Section] instance.
  Section({
    required this.key,
    this.questions = const [],
    required this.title,
  });

  String key;

  List<Question> questions;

  LocalizedText title;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Section &&
    other.key == key &&
    _deepEquality.equals(other.questions, questions) &&
    other.title == title;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (key.hashCode) +
    (questions.hashCode) +
    (title.hashCode);

  @override
  String toString() => 'Section[key=$key, questions=$questions, title=$title]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'key'] = this.key;
      json[r'questions'] = this.questions;
      json[r'title'] = this.title;
    return json;
  }

  /// Returns a new [Section] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Section? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'key'), 'Required key "Section[key]" is missing from JSON.');
        assert(json[r'key'] != null, 'Required key "Section[key]" has a null value in JSON.');
        assert(json.containsKey(r'questions'), 'Required key "Section[questions]" is missing from JSON.');
        assert(json[r'questions'] != null, 'Required key "Section[questions]" has a null value in JSON.');
        assert(json.containsKey(r'title'), 'Required key "Section[title]" is missing from JSON.');
        assert(json[r'title'] != null, 'Required key "Section[title]" has a null value in JSON.');
        return true;
      }());

      return Section(
        key: mapValueOfType<String>(json, r'key')!,
        questions: Question.listFromJson(json[r'questions']),
        title: LocalizedText.fromJson(json[r'title'])!,
      );
    }
    return null;
  }

  static List<Section> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Section>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Section.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Section> mapFromJson(dynamic json) {
    final map = <String, Section>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Section.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Section-objects as value to a dart map
  static Map<String, List<Section>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Section>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Section.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'questions',
    'title',
  };
}

