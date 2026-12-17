//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Question {
  /// Returns a new [Question] instance.
  Question({
    this.forEach,
    this.help,
    required this.key,
    required this.label,
    this.maximum,
    this.minimum,
    this.options = const [],
    this.showIf,
    required this.type,
    this.unit,
  });

  /// Asked once for every option chosen in this earlier multi-choice question.
  String? forEach;

  LocalizedText? help;

  String key;

  LocalizedText label;

  num? maximum;

  num? minimum;

  List<Option>? options;

  Condition? showIf;

  QuestionType type;

  String? unit;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Question &&
    other.forEach == forEach &&
    other.help == help &&
    other.key == key &&
    other.label == label &&
    other.maximum == maximum &&
    other.minimum == minimum &&
    _deepEquality.equals(other.options, options) &&
    other.showIf == showIf &&
    other.type == type &&
    other.unit == unit;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (forEach == null ? 0 : forEach!.hashCode) +
    (help == null ? 0 : help!.hashCode) +
    (key.hashCode) +
    (label.hashCode) +
    (maximum == null ? 0 : maximum!.hashCode) +
    (minimum == null ? 0 : minimum!.hashCode) +
    (options == null ? 0 : options!.hashCode) +
    (showIf == null ? 0 : showIf!.hashCode) +
    (type.hashCode) +
    (unit == null ? 0 : unit!.hashCode);

  @override
  String toString() => 'Question[forEach=$forEach, help=$help, key=$key, label=$label, maximum=$maximum, minimum=$minimum, options=$options, showIf=$showIf, type=$type, unit=$unit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.forEach != null) {
      json[r'for_each'] = this.forEach;
    } else {
      json[r'for_each'] = null;
    }
    if (this.help != null) {
      json[r'help'] = this.help;
    } else {
      json[r'help'] = null;
    }
      json[r'key'] = this.key;
      json[r'label'] = this.label;
    if (this.maximum != null) {
      json[r'maximum'] = this.maximum;
    } else {
      json[r'maximum'] = null;
    }
    if (this.minimum != null) {
      json[r'minimum'] = this.minimum;
    } else {
      json[r'minimum'] = null;
    }
    if (this.options != null) {
      json[r'options'] = this.options;
    } else {
      json[r'options'] = null;
    }
    if (this.showIf != null) {
      json[r'show_if'] = this.showIf;
    } else {
      json[r'show_if'] = null;
    }
      json[r'type'] = this.type;
    if (this.unit != null) {
      json[r'unit'] = this.unit;
    } else {
      json[r'unit'] = null;
    }
    return json;
  }

  /// Returns a new [Question] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Question? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'key'), 'Required key "Question[key]" is missing from JSON.');
        assert(json[r'key'] != null, 'Required key "Question[key]" has a null value in JSON.');
        assert(json.containsKey(r'label'), 'Required key "Question[label]" is missing from JSON.');
        assert(json[r'label'] != null, 'Required key "Question[label]" has a null value in JSON.');
        assert(json.containsKey(r'type'), 'Required key "Question[type]" is missing from JSON.');
        assert(json[r'type'] != null, 'Required key "Question[type]" has a null value in JSON.');
        return true;
      }());

      return Question(
        forEach: mapValueOfType<String>(json, r'for_each'),
        help: LocalizedText.fromJson(json[r'help']),
        key: mapValueOfType<String>(json, r'key')!,
        label: LocalizedText.fromJson(json[r'label'])!,
        maximum: json[r'maximum'] == null
            ? null
            : num.parse('${json[r'maximum']}'),
        minimum: json[r'minimum'] == null
            ? null
            : num.parse('${json[r'minimum']}'),
        options: Option.listFromJson(json[r'options']),
        showIf: Condition.fromJson(json[r'show_if']),
        type: QuestionType.fromJson(json[r'type'])!,
        unit: mapValueOfType<String>(json, r'unit'),
      );
    }
    return null;
  }

  static List<Question> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Question>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Question.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Question> mapFromJson(dynamic json) {
    final map = <String, Question>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Question.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Question-objects as value to a dart map
  static Map<String, List<Question>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Question>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Question.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'key',
    'label',
    'type',
  };
}

