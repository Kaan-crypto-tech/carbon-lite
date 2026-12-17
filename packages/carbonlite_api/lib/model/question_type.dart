//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


enum QuestionType {
  singleChoice._(r'single_choice'),
  multiChoice._(r'multi_choice'),
  count._(r'count'),
  number._(r'number'),
  ;

  /// Instantiate a new enum with the provided value.
  const QuestionType._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [QuestionType] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static QuestionType? fromJson(dynamic value) => QuestionTypeTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [QuestionType]
  /// that were successfully decoded from the passed [JSON][json].
  static List<QuestionType> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <QuestionType>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = QuestionType.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [QuestionType] to String,
/// and [decode] dynamic data back to [QuestionType].
class QuestionTypeTypeTransformer {
  factory QuestionTypeTypeTransformer() => _instance ??= const QuestionTypeTypeTransformer._();

  const QuestionTypeTypeTransformer._();

  /// Encodes this enum as a value suitable for JSON.
  String encode(QuestionType data) => data._value;

  /// Returns the instance of [QuestionType] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  QuestionType? decode(dynamic data, {bool allowNull = true}) {
    if (data is QuestionType) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'single_choice': return QuestionType.singleChoice;
        case r'multi_choice': return QuestionType.multiChoice;
        case r'count': return QuestionType.count;
        case r'number': return QuestionType.number;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static QuestionTypeTypeTransformer? _instance;
}

