//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ProfileResponse {
  /// Returns a new [ProfileResponse] instance.
  ProfileResponse({
    required this.ageBand,
    required this.city,
    required this.countryCode,
    required this.language,
    required this.revision,
    required this.timezone,
    required this.updatedAt,
  });

  AgeBand? ageBand;

  String? city;

  String? countryCode;

  Language? language;

  int revision;

  String? timezone;

  DateTime? updatedAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ProfileResponse &&
    other.ageBand == ageBand &&
    other.city == city &&
    other.countryCode == countryCode &&
    other.language == language &&
    other.revision == revision &&
    other.timezone == timezone &&
    other.updatedAt == updatedAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (ageBand == null ? 0 : ageBand!.hashCode) +
    (city == null ? 0 : city!.hashCode) +
    (countryCode == null ? 0 : countryCode!.hashCode) +
    (language == null ? 0 : language!.hashCode) +
    (revision.hashCode) +
    (timezone == null ? 0 : timezone!.hashCode) +
    (updatedAt == null ? 0 : updatedAt!.hashCode);

  @override
  String toString() => 'ProfileResponse[ageBand=$ageBand, city=$city, countryCode=$countryCode, language=$language, revision=$revision, timezone=$timezone, updatedAt=$updatedAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.ageBand != null) {
      json[r'age_band'] = this.ageBand;
    } else {
      json[r'age_band'] = null;
    }
    if (this.city != null) {
      json[r'city'] = this.city;
    } else {
      json[r'city'] = null;
    }
    if (this.countryCode != null) {
      json[r'country_code'] = this.countryCode;
    } else {
      json[r'country_code'] = null;
    }
    if (this.language != null) {
      json[r'language'] = this.language;
    } else {
      json[r'language'] = null;
    }
      json[r'revision'] = this.revision;
    if (this.timezone != null) {
      json[r'timezone'] = this.timezone;
    } else {
      json[r'timezone'] = null;
    }
    if (this.updatedAt != null) {
      json[r'updated_at'] = this.updatedAt!.toUtc().toIso8601String();
    } else {
      json[r'updated_at'] = null;
    }
    return json;
  }

  /// Returns a new [ProfileResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ProfileResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'age_band'), 'Required key "ProfileResponse[age_band]" is missing from JSON.');
        assert(json.containsKey(r'city'), 'Required key "ProfileResponse[city]" is missing from JSON.');
        assert(json.containsKey(r'country_code'), 'Required key "ProfileResponse[country_code]" is missing from JSON.');
        assert(json.containsKey(r'language'), 'Required key "ProfileResponse[language]" is missing from JSON.');
        assert(json.containsKey(r'revision'), 'Required key "ProfileResponse[revision]" is missing from JSON.');
        assert(json[r'revision'] != null, 'Required key "ProfileResponse[revision]" has a null value in JSON.');
        assert(json.containsKey(r'timezone'), 'Required key "ProfileResponse[timezone]" is missing from JSON.');
        assert(json.containsKey(r'updated_at'), 'Required key "ProfileResponse[updated_at]" is missing from JSON.');
        return true;
      }());

      return ProfileResponse(
        ageBand: AgeBand.fromJson(json[r'age_band']),
        city: mapValueOfType<String>(json, r'city'),
        countryCode: mapValueOfType<String>(json, r'country_code'),
        language: Language.fromJson(json[r'language']),
        revision: mapValueOfType<int>(json, r'revision')!,
        timezone: mapValueOfType<String>(json, r'timezone'),
        updatedAt: mapDateTime(json, r'updated_at', r''),
      );
    }
    return null;
  }

  static List<ProfileResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ProfileResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ProfileResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ProfileResponse> mapFromJson(dynamic json) {
    final map = <String, ProfileResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ProfileResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ProfileResponse-objects as value to a dart map
  static Map<String, List<ProfileResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ProfileResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ProfileResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'age_band',
    'city',
    'country_code',
    'language',
    'revision',
    'timezone',
    'updated_at',
  };
}

