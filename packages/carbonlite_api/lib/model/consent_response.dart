//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ConsentResponse {
  /// Returns a new [ConsentResponse] instance.
  ConsentResponse({
    required this.availableDocument,
    required this.changedAt,
    required this.granted,
    required this.grantedVersion,
    required this.purpose,
  });

  ConsentDocument? availableDocument;

  DateTime? changedAt;

  bool granted;

  int? grantedVersion;

  ConsentPurpose purpose;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ConsentResponse &&
    other.availableDocument == availableDocument &&
    other.changedAt == changedAt &&
    other.granted == granted &&
    other.grantedVersion == grantedVersion &&
    other.purpose == purpose;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (availableDocument == null ? 0 : availableDocument!.hashCode) +
    (changedAt == null ? 0 : changedAt!.hashCode) +
    (granted.hashCode) +
    (grantedVersion == null ? 0 : grantedVersion!.hashCode) +
    (purpose.hashCode);

  @override
  String toString() => 'ConsentResponse[availableDocument=$availableDocument, changedAt=$changedAt, granted=$granted, grantedVersion=$grantedVersion, purpose=$purpose]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.availableDocument != null) {
      json[r'available_document'] = this.availableDocument;
    } else {
      json[r'available_document'] = null;
    }
    if (this.changedAt != null) {
      json[r'changed_at'] = this.changedAt!.toUtc().toIso8601String();
    } else {
      json[r'changed_at'] = null;
    }
      json[r'granted'] = this.granted;
    if (this.grantedVersion != null) {
      json[r'granted_version'] = this.grantedVersion;
    } else {
      json[r'granted_version'] = null;
    }
      json[r'purpose'] = this.purpose;
    return json;
  }

  /// Returns a new [ConsentResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ConsentResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'available_document'), 'Required key "ConsentResponse[available_document]" is missing from JSON.');
        assert(json.containsKey(r'changed_at'), 'Required key "ConsentResponse[changed_at]" is missing from JSON.');
        assert(json.containsKey(r'granted'), 'Required key "ConsentResponse[granted]" is missing from JSON.');
        assert(json[r'granted'] != null, 'Required key "ConsentResponse[granted]" has a null value in JSON.');
        assert(json.containsKey(r'granted_version'), 'Required key "ConsentResponse[granted_version]" is missing from JSON.');
        assert(json.containsKey(r'purpose'), 'Required key "ConsentResponse[purpose]" is missing from JSON.');
        assert(json[r'purpose'] != null, 'Required key "ConsentResponse[purpose]" has a null value in JSON.');
        return true;
      }());

      return ConsentResponse(
        availableDocument: ConsentDocument.fromJson(json[r'available_document']),
        changedAt: mapDateTime(json, r'changed_at', r''),
        granted: mapValueOfType<bool>(json, r'granted')!,
        grantedVersion: mapValueOfType<int>(json, r'granted_version'),
        purpose: ConsentPurpose.fromJson(json[r'purpose'])!,
      );
    }
    return null;
  }

  static List<ConsentResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ConsentResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ConsentResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ConsentResponse> mapFromJson(dynamic json) {
    final map = <String, ConsentResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ConsentResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ConsentResponse-objects as value to a dart map
  static Map<String, List<ConsentResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ConsentResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ConsentResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'available_document',
    'changed_at',
    'granted',
    'granted_version',
    'purpose',
  };
}

