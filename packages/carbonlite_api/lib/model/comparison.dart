//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Comparison {
  /// Returns a new [Comparison] instance.
  Comparison({
    required this.factor,
    required this.kgCo2e,
    required this.reason,
    required this.status,
  });

  FactorReference? factor;

  num? kgCo2e;

  UncomputableReason? reason;

  ResultStatus status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Comparison &&
    other.factor == factor &&
    other.kgCo2e == kgCo2e &&
    other.reason == reason &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (factor == null ? 0 : factor!.hashCode) +
    (kgCo2e == null ? 0 : kgCo2e!.hashCode) +
    (reason == null ? 0 : reason!.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'Comparison[factor=$factor, kgCo2e=$kgCo2e, reason=$reason, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.factor != null) {
      json[r'factor'] = this.factor;
    } else {
      json[r'factor'] = null;
    }
    if (this.kgCo2e != null) {
      json[r'kg_co2e'] = this.kgCo2e;
    } else {
      json[r'kg_co2e'] = null;
    }
    if (this.reason != null) {
      json[r'reason'] = this.reason;
    } else {
      json[r'reason'] = null;
    }
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [Comparison] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Comparison? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'factor'), 'Required key "Comparison[factor]" is missing from JSON.');
        assert(json.containsKey(r'kg_co2e'), 'Required key "Comparison[kg_co2e]" is missing from JSON.');
        assert(json.containsKey(r'reason'), 'Required key "Comparison[reason]" is missing from JSON.');
        assert(json.containsKey(r'status'), 'Required key "Comparison[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "Comparison[status]" has a null value in JSON.');
        return true;
      }());

      return Comparison(
        factor: FactorReference.fromJson(json[r'factor']),
        kgCo2e: json[r'kg_co2e'] == null
            ? null
            : num.parse('${json[r'kg_co2e']}'),
        reason: UncomputableReason.fromJson(json[r'reason']),
        status: ResultStatus.fromJson(json[r'status'])!,
      );
    }
    return null;
  }

  static List<Comparison> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Comparison>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Comparison.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Comparison> mapFromJson(dynamic json) {
    final map = <String, Comparison>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Comparison.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Comparison-objects as value to a dart map
  static Map<String, List<Comparison>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Comparison>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Comparison.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'factor',
    'kg_co2e',
    'reason',
    'status',
  };
}

