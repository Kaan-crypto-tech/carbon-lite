//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class DayFootprint {
  /// Returns a new [DayFootprint] instance.
  DayFootprint({
    required this.approximateCount,
    this.categories = const [],
    required this.entryCount,
    required this.kgCo2e,
    required this.localDate,
    this.missing = const [],
    this.sources = const [],
    required this.status,
    required this.uncomputableCount,
  });

  /// Entries whose amount is the user's estimate.
  int approximateCount;

  /// Every category that can be logged. Others are not part of the total.
  List<CategoryTotal> categories;

  int entryCount;

  /// Sum of the entries with a result. Null: unknown, not zero.
  num? kgCo2e;

  DateTime localDate;

  List<MissingResults> missing;

  /// Sources of the factors that were used.
  List<SourceReference> sources;

  TotalStatus status;

  int uncomputableCount;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DayFootprint &&
    other.approximateCount == approximateCount &&
    _deepEquality.equals(other.categories, categories) &&
    other.entryCount == entryCount &&
    other.kgCo2e == kgCo2e &&
    other.localDate == localDate &&
    _deepEquality.equals(other.missing, missing) &&
    _deepEquality.equals(other.sources, sources) &&
    other.status == status &&
    other.uncomputableCount == uncomputableCount;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (approximateCount.hashCode) +
    (categories.hashCode) +
    (entryCount.hashCode) +
    (kgCo2e == null ? 0 : kgCo2e!.hashCode) +
    (localDate.hashCode) +
    (missing.hashCode) +
    (sources.hashCode) +
    (status.hashCode) +
    (uncomputableCount.hashCode);

  @override
  String toString() => 'DayFootprint[approximateCount=$approximateCount, categories=$categories, entryCount=$entryCount, kgCo2e=$kgCo2e, localDate=$localDate, missing=$missing, sources=$sources, status=$status, uncomputableCount=$uncomputableCount]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'approximate_count'] = this.approximateCount;
      json[r'categories'] = this.categories;
      json[r'entry_count'] = this.entryCount;
    if (this.kgCo2e != null) {
      json[r'kg_co2e'] = this.kgCo2e;
    } else {
      json[r'kg_co2e'] = null;
    }
      json[r'local_date'] = _dateFormatter.format(this.localDate);
      json[r'missing'] = this.missing;
      json[r'sources'] = this.sources;
      json[r'status'] = this.status;
      json[r'uncomputable_count'] = this.uncomputableCount;
    return json;
  }

  /// Returns a new [DayFootprint] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static DayFootprint? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'approximate_count'), 'Required key "DayFootprint[approximate_count]" is missing from JSON.');
        assert(json[r'approximate_count'] != null, 'Required key "DayFootprint[approximate_count]" has a null value in JSON.');
        assert(json.containsKey(r'categories'), 'Required key "DayFootprint[categories]" is missing from JSON.');
        assert(json[r'categories'] != null, 'Required key "DayFootprint[categories]" has a null value in JSON.');
        assert(json.containsKey(r'entry_count'), 'Required key "DayFootprint[entry_count]" is missing from JSON.');
        assert(json[r'entry_count'] != null, 'Required key "DayFootprint[entry_count]" has a null value in JSON.');
        assert(json.containsKey(r'kg_co2e'), 'Required key "DayFootprint[kg_co2e]" is missing from JSON.');
        assert(json.containsKey(r'local_date'), 'Required key "DayFootprint[local_date]" is missing from JSON.');
        assert(json[r'local_date'] != null, 'Required key "DayFootprint[local_date]" has a null value in JSON.');
        assert(json.containsKey(r'missing'), 'Required key "DayFootprint[missing]" is missing from JSON.');
        assert(json[r'missing'] != null, 'Required key "DayFootprint[missing]" has a null value in JSON.');
        assert(json.containsKey(r'sources'), 'Required key "DayFootprint[sources]" is missing from JSON.');
        assert(json[r'sources'] != null, 'Required key "DayFootprint[sources]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "DayFootprint[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "DayFootprint[status]" has a null value in JSON.');
        assert(json.containsKey(r'uncomputable_count'), 'Required key "DayFootprint[uncomputable_count]" is missing from JSON.');
        assert(json[r'uncomputable_count'] != null, 'Required key "DayFootprint[uncomputable_count]" has a null value in JSON.');
        return true;
      }());

      return DayFootprint(
        approximateCount: mapValueOfType<int>(json, r'approximate_count')!,
        categories: CategoryTotal.listFromJson(json[r'categories']),
        entryCount: mapValueOfType<int>(json, r'entry_count')!,
        kgCo2e: json[r'kg_co2e'] == null
            ? null
            : num.parse('${json[r'kg_co2e']}'),
        localDate: mapDateTime(json, r'local_date', r'')!,
        missing: MissingResults.listFromJson(json[r'missing']),
        sources: SourceReference.listFromJson(json[r'sources']),
        status: TotalStatus.fromJson(json[r'status'])!,
        uncomputableCount: mapValueOfType<int>(json, r'uncomputable_count')!,
      );
    }
    return null;
  }

  static List<DayFootprint> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DayFootprint>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DayFootprint.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DayFootprint> mapFromJson(dynamic json) {
    final map = <String, DayFootprint>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = DayFootprint.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DayFootprint-objects as value to a dart map
  static Map<String, List<DayFootprint>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DayFootprint>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DayFootprint.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'approximate_count',
    'categories',
    'entry_count',
    'kg_co2e',
    'local_date',
    'missing',
    'sources',
    'status',
    'uncomputable_count',
  };
}

