//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class Alternative {
  /// Returns a new [Alternative] instance.
  Alternative({
    this.consumption,
    this.fuel,
    required this.mode,
  });

  /// Cars only, per 100 km in the fuel's unit. Null: not known.
  ///
  /// Minimum value: 0.0
  /// Maximum value: 60.0
  num? consumption;

  /// Cars only.
  String? fuel;

  String mode;

  @override
  bool operator ==(Object other) => identical(this, other) || other is Alternative &&
    other.consumption == consumption &&
    other.fuel == fuel &&
    other.mode == mode;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (consumption == null ? 0 : consumption!.hashCode) +
    (fuel == null ? 0 : fuel!.hashCode) +
    (mode.hashCode);

  @override
  String toString() => 'Alternative[consumption=$consumption, fuel=$fuel, mode=$mode]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.consumption != null) {
      json[r'consumption'] = this.consumption;
    } else {
      json[r'consumption'] = null;
    }
    if (this.fuel != null) {
      json[r'fuel'] = this.fuel;
    } else {
      json[r'fuel'] = null;
    }
      json[r'mode'] = this.mode;
    return json;
  }

  /// Returns a new [Alternative] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static Alternative? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'mode'), 'Required key "Alternative[mode]" is missing from JSON.');
        assert(json[r'mode'] != null, 'Required key "Alternative[mode]" has a null value in JSON.');
        return true;
      }());

      return Alternative(
        consumption: json[r'consumption'] == null
            ? null
            : num.parse('${json[r'consumption']}'),
        fuel: mapValueOfType<String>(json, r'fuel'),
        mode: mapValueOfType<String>(json, r'mode')!,
      );
    }
    return null;
  }

  static List<Alternative> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <Alternative>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = Alternative.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, Alternative> mapFromJson(dynamic json) {
    final map = <String, Alternative>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = Alternative.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of Alternative-objects as value to a dart map
  static Map<String, List<Alternative>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<Alternative>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = Alternative.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'mode',
  };
}

