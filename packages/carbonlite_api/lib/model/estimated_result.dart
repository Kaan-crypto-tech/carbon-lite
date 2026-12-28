//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class EstimatedResult {
  /// Returns a new [EstimatedResult] instance.
  EstimatedResult({
    required this.calculatedAt,
    required this.factor,
    required this.kgCo2e,
    required this.method,
    required this.methodVersion,
    required this.reason,
    required this.status,
  });

  DateTime calculatedAt;

  FactorReference? factor;

  num? kgCo2e;

  CalculationMethod method;

  int methodVersion;

  UncomputableReason? reason;

  ResultStatus status;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EstimatedResult &&
    other.calculatedAt == calculatedAt &&
    other.factor == factor &&
    other.kgCo2e == kgCo2e &&
    other.method == method &&
    other.methodVersion == methodVersion &&
    other.reason == reason &&
    other.status == status;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (calculatedAt.hashCode) +
    (factor == null ? 0 : factor!.hashCode) +
    (kgCo2e == null ? 0 : kgCo2e!.hashCode) +
    (method.hashCode) +
    (methodVersion.hashCode) +
    (reason == null ? 0 : reason!.hashCode) +
    (status.hashCode);

  @override
  String toString() => 'EstimatedResult[calculatedAt=$calculatedAt, factor=$factor, kgCo2e=$kgCo2e, method=$method, methodVersion=$methodVersion, reason=$reason, status=$status]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'calculated_at'] = this.calculatedAt.toUtc().toIso8601String();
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
      json[r'method'] = this.method;
      json[r'method_version'] = this.methodVersion;
    if (this.reason != null) {
      json[r'reason'] = this.reason;
    } else {
      json[r'reason'] = null;
    }
      json[r'status'] = this.status;
    return json;
  }

  /// Returns a new [EstimatedResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EstimatedResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'calculated_at'), 'Required key "EstimatedResult[calculated_at]" is missing from JSON.');
        assert(json[r'calculated_at'] != null, 'Required key "EstimatedResult[calculated_at]" has a null value in JSON.');
        assert(json.containsKey(r'factor'), 'Required key "EstimatedResult[factor]" is missing from JSON.');
        assert(json.containsKey(r'kg_co2e'), 'Required key "EstimatedResult[kg_co2e]" is missing from JSON.');
        assert(json.containsKey(r'method'), 'Required key "EstimatedResult[method]" is missing from JSON.');
        assert(json[r'method'] != null, 'Required key "EstimatedResult[method]" has a null value in JSON.');
        assert(json.containsKey(r'method_version'), 'Required key "EstimatedResult[method_version]" is missing from JSON.');
        assert(json[r'method_version'] != null, 'Required key "EstimatedResult[method_version]" has a null value in JSON.');
        assert(json.containsKey(r'reason'), 'Required key "EstimatedResult[reason]" is missing from JSON.');
        assert(json.containsKey(r'status'), 'Required key "EstimatedResult[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "EstimatedResult[status]" has a null value in JSON.');
        return true;
      }());

      return EstimatedResult(
        calculatedAt: mapDateTime(json, r'calculated_at', r'')!,
        factor: FactorReference.fromJson(json[r'factor']),
        kgCo2e: json[r'kg_co2e'] == null
            ? null
            : num.parse('${json[r'kg_co2e']}'),
        method: CalculationMethod.fromJson(json[r'method'])!,
        methodVersion: mapValueOfType<int>(json, r'method_version')!,
        reason: UncomputableReason.fromJson(json[r'reason']),
        status: ResultStatus.fromJson(json[r'status'])!,
      );
    }
    return null;
  }

  static List<EstimatedResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EstimatedResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EstimatedResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EstimatedResult> mapFromJson(dynamic json) {
    final map = <String, EstimatedResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EstimatedResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EstimatedResult-objects as value to a dart map
  static Map<String, List<EstimatedResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EstimatedResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EstimatedResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'calculated_at',
    'factor',
    'kg_co2e',
    'method',
    'method_version',
    'reason',
    'status',
  };
}

