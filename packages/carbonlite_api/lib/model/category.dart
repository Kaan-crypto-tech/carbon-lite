//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


enum Category {
  food._(r'food'),
  transport._(r'transport'),
  ;

  /// Instantiate a new enum with the provided value.
  const Category._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [Category] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static Category? fromJson(dynamic value) => CategoryTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [Category]
  /// that were successfully decoded from the passed [JSON][json].
  static List<Category> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Category>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Category.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [Category] to String,
/// and [decode] dynamic data back to [Category].
class CategoryTypeTransformer {
  factory CategoryTypeTransformer() => _instance ??= const CategoryTypeTransformer._();

  const CategoryTypeTransformer._();

  /// Encodes this enum as a value suitable for JSON.
  String encode(Category data) => data._value;

  /// Returns the instance of [Category] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  Category? decode(dynamic data, {bool allowNull = true}) {
    if (data is Category) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'food': return Category.food;
        case r'transport': return Category.transport;
        default:
          if (!allowNull) {
            throw ArgumentError('Unknown enum value to decode: $data');
          }
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static CategoryTypeTransformer? _instance;
}

