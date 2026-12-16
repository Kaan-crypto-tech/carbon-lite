//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ErrorBody {
  /// Returns a new [ErrorBody] instance.
  ErrorBody({
    required this.code,
    this.details = const {},
    required this.message,
    required this.requestId,
  });

  String code;

  Map<String, Object>? details;

  String message;

  String requestId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ErrorBody &&
    other.code == code &&
    _deepEquality.equals(other.details, details) &&
    other.message == message &&
    other.requestId == requestId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (code.hashCode) +
    (details == null ? 0 : details!.hashCode) +
    (message.hashCode) +
    (requestId.hashCode);

  @override
  String toString() => 'ErrorBody[code=$code, details=$details, message=$message, requestId=$requestId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'code'] = this.code;
    if (this.details != null) {
      json[r'details'] = this.details;
    } else {
      json[r'details'] = null;
    }
      json[r'message'] = this.message;
      json[r'request_id'] = this.requestId;
    return json;
  }

  /// Returns a new [ErrorBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ErrorBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'code'), 'Required key "ErrorBody[code]" is missing from JSON.');
        assert(json[r'code'] != null, 'Required key "ErrorBody[code]" has a null value in JSON.');
        assert(json.containsKey(r'message'), 'Required key "ErrorBody[message]" is missing from JSON.');
        assert(json[r'message'] != null, 'Required key "ErrorBody[message]" has a null value in JSON.');
        assert(json.containsKey(r'request_id'), 'Required key "ErrorBody[request_id]" is missing from JSON.');
        assert(json[r'request_id'] != null, 'Required key "ErrorBody[request_id]" has a null value in JSON.');
        return true;
      }());

      return ErrorBody(
        code: mapValueOfType<String>(json, r'code')!,
        details: mapCastOfType<String, Object>(json, r'details') ?? const {},
        message: mapValueOfType<String>(json, r'message')!,
        requestId: mapValueOfType<String>(json, r'request_id')!,
      );
    }
    return null;
  }

  static List<ErrorBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ErrorBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ErrorBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ErrorBody> mapFromJson(dynamic json) {
    final map = <String, ErrorBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ErrorBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ErrorBody-objects as value to a dart map
  static Map<String, List<ErrorBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ErrorBody>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ErrorBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'code',
    'message',
    'request_id',
  };
}

