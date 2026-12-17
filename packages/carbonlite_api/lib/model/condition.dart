//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Condition {
  /// Returns a new [Condition] instance.
  Condition({
    this.anyOf = const [],
    required this.question,
  });

  List<String> anyOf;

  String question;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Condition &&
    _deepEquality.equals(other.anyOf, anyOf) &&
    other.question == question;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (anyOf.hashCode) +
    (question.hashCode);

  @override
  String toString() => 'Condition[anyOf=$anyOf, question=$question]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'any_of'] = this.anyOf;
      json[r'question'] = this.question;
    return json;
  }

  /// Returns a new [Condition] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Condition? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'any_of'), 'Required key "Condition[any_of]" is missing from JSON.');
        assert(json[r'any_of'] != null, 'Required key "Condition[any_of]" has a null value in JSON.');
        assert(json.containsKey(r'question'), 'Required key "Condition[question]" is missing from JSON.');
        assert(json[r'question'] != null, 'Required key "Condition[question]" has a null value in JSON.');
        return true;
      }());

      return Condition(
        anyOf: json[r'any_of'] is Iterable
            ? (json[r'any_of'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        question: mapValueOfType<String>(json, r'question')!,
      );
    }
    return null;
  }

  static List<Condition> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Condition>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Condition.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Condition> mapFromJson(dynamic json) {
    final map = <String, Condition>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Condition.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Condition-objects as value to a dart map
  static Map<String, List<Condition>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Condition>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Condition.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'any_of',
    'question',
  };
}

