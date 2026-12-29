//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class CategoryTotal {
  /// Returns a new [CategoryTotal] instance.
  CategoryTotal({
    required this.category,
    required this.entryCount,
    required this.kgCo2e,
    required this.status,
    required this.uncomputableCount,
  });

  Category category;

  int entryCount;

  /// Null: unknown, not zero.
  num? kgCo2e;

  TotalStatus status;

  int uncomputableCount;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CategoryTotal &&
    other.category == category &&
    other.entryCount == entryCount &&
    other.kgCo2e == kgCo2e &&
    other.status == status &&
    other.uncomputableCount == uncomputableCount;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (category.hashCode) +
    (entryCount.hashCode) +
    (kgCo2e == null ? 0 : kgCo2e!.hashCode) +
    (status.hashCode) +
    (uncomputableCount.hashCode);

  @override
  String toString() => 'CategoryTotal[category=$category, entryCount=$entryCount, kgCo2e=$kgCo2e, status=$status, uncomputableCount=$uncomputableCount]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'category'] = this.category;
      json[r'entry_count'] = this.entryCount;
    if (this.kgCo2e != null) {
      json[r'kg_co2e'] = this.kgCo2e;
    } else {
      json[r'kg_co2e'] = null;
    }
      json[r'status'] = this.status;
      json[r'uncomputable_count'] = this.uncomputableCount;
    return json;
  }

  /// Returns a new [CategoryTotal] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CategoryTotal? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'category'), 'Required key "CategoryTotal[category]" is missing from JSON.');
        assert(json[r'category'] != null, 'Required key "CategoryTotal[category]" has a null value in JSON.');
        assert(json.containsKey(r'entry_count'), 'Required key "CategoryTotal[entry_count]" is missing from JSON.');
        assert(json[r'entry_count'] != null, 'Required key "CategoryTotal[entry_count]" has a null value in JSON.');
        assert(json.containsKey(r'kg_co2e'), 'Required key "CategoryTotal[kg_co2e]" is missing from JSON.');
        assert(json.containsKey(r'status'), 'Required key "CategoryTotal[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "CategoryTotal[status]" has a null value in JSON.');
        assert(json.containsKey(r'uncomputable_count'), 'Required key "CategoryTotal[uncomputable_count]" is missing from JSON.');
        assert(json[r'uncomputable_count'] != null, 'Required key "CategoryTotal[uncomputable_count]" has a null value in JSON.');
        return true;
      }());

      return CategoryTotal(
        category: Category.fromJson(json[r'category'])!,
        entryCount: mapValueOfType<int>(json, r'entry_count')!,
        kgCo2e: json[r'kg_co2e'] == null
            ? null
            : num.parse('${json[r'kg_co2e']}'),
        status: TotalStatus.fromJson(json[r'status'])!,
        uncomputableCount: mapValueOfType<int>(json, r'uncomputable_count')!,
      );
    }
    return null;
  }

  static List<CategoryTotal> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CategoryTotal>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CategoryTotal.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CategoryTotal> mapFromJson(dynamic json) {
    final map = <String, CategoryTotal>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CategoryTotal.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CategoryTotal-objects as value to a dart map
  static Map<String, List<CategoryTotal>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CategoryTotal>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CategoryTotal.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'category',
    'entry_count',
    'kg_co2e',
    'status',
    'uncomputable_count',
  };
}

