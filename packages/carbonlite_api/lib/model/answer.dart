//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Answer {
  /// Returns a new [Answer] instance.
  Answer({
    this.choice,
    this.choices = const [],
    this.item,
    this.number,
    required this.questionKey,
    this.unknown = false,
  });

  String? choice;

  List<String>? choices;

  /// The option a repeated (for_each) question is about.
  String? item;

  num? number;

  String questionKey;

  bool unknown;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Answer &&
    other.choice == choice &&
    _deepEquality.equals(other.choices, choices) &&
    other.item == item &&
    other.number == number &&
    other.questionKey == questionKey &&
    other.unknown == unknown;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (choice == null ? 0 : choice!.hashCode) +
    (choices == null ? 0 : choices!.hashCode) +
    (item == null ? 0 : item!.hashCode) +
    (number == null ? 0 : number!.hashCode) +
    (questionKey.hashCode) +
    (unknown.hashCode);

  @override
  String toString() => 'Answer[choice=$choice, choices=$choices, item=$item, number=$number, questionKey=$questionKey, unknown=$unknown]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.choice != null) {
      json[r'choice'] = this.choice;
    } else {
      json[r'choice'] = null;
    }
    if (this.choices != null) {
      json[r'choices'] = this.choices;
    } else {
      json[r'choices'] = null;
    }
    if (this.item != null) {
      json[r'item'] = this.item;
    } else {
      json[r'item'] = null;
    }
    if (this.number != null) {
      json[r'number'] = this.number;
    } else {
      json[r'number'] = null;
    }
      json[r'question_key'] = this.questionKey;
      json[r'unknown'] = this.unknown;
    return json;
  }

  /// Returns a new [Answer] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Answer? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'question_key'), 'Required key "Answer[question_key]" is missing from JSON.');
        assert(json[r'question_key'] != null, 'Required key "Answer[question_key]" has a null value in JSON.');
        return true;
      }());

      return Answer(
        choice: mapValueOfType<String>(json, r'choice'),
        choices: json[r'choices'] is Iterable
            ? (json[r'choices'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        item: mapValueOfType<String>(json, r'item'),
        number: json[r'number'] == null
            ? null
            : num.parse('${json[r'number']}'),
        questionKey: mapValueOfType<String>(json, r'question_key')!,
        unknown: mapValueOfType<bool>(json, r'unknown') ?? false,
      );
    }
    return null;
  }

  static List<Answer> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Answer>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Answer.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Answer> mapFromJson(dynamic json) {
    final map = <String, Answer>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Answer.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Answer-objects as value to a dart map
  static Map<String, List<Answer>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Answer>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Answer.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'question_key',
  };
}

