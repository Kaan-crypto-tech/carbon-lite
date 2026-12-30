//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class ApiClient {
  ApiClient({this.basePath = 'http://localhost', this.authentication,});

  final String basePath;
  final Authentication? authentication;

  var _client = Client();
  final _defaultHeaderMap = <String, String>{};

  /// Returns the current HTTP [Client] instance to use in this class.
  ///
  /// The return value is guaranteed to never be null.
  Client get client => _client;

  /// Requests to use a new HTTP [Client] in this class.
  set client(Client newClient) {
    _client = newClient;
  }

  Map<String, String> get defaultHeaderMap => _defaultHeaderMap;

  void addDefaultHeader(String key, String value) {
     _defaultHeaderMap[key] = value;
  }

  // We don't use a Map<String, String> for queryParams.
  // If collectionFormat is 'multi', a key might appear multiple times.
  Future<Response> invokeAPI(
    String path,
    String method,
    List<QueryParam> queryParams,
    Object? body,
    Map<String, String> headerParams,
    Map<String, String> formParams,
    String? contentType, {
    Future<void>? abortTrigger,
  }) async {
    await authentication?.applyToParams(queryParams, headerParams);

    headerParams.addAll(_defaultHeaderMap);
    if (contentType != null) {
      headerParams['Content-Type'] = contentType;
    }

    final urlEncodedQueryParams = queryParams.map((param) => '$param');
    final queryString = urlEncodedQueryParams.isNotEmpty ? '?${urlEncodedQueryParams.join('&')}' : '';
    final uri = Uri.parse('$basePath$path$queryString');

    try {
      // Special case for uploading a single file which isn't a 'multipart/form-data'.
      if (
        body is MultipartFile && (contentType == null ||
        !contentType.toLowerCase().startsWith('multipart/form-data'))
      ) {
        final request = AbortableStreamedRequest(method, uri, abortTrigger: abortTrigger);
        request.headers.addAll(headerParams);
        request.contentLength = body.length;
        body.finalize().listen(
          request.sink.add,
          onDone: request.sink.close,
          // ignore: avoid_types_on_closure_parameters
          onError: (Object error, StackTrace trace) => request.sink.close(),
          cancelOnError: true,
        );
        final response = await _client.send(request);
        return Response.fromStream(response);
      }

      if (body is MultipartRequest) {
        final request = AbortableMultipartRequest(method, uri, abortTrigger: abortTrigger);
        request.fields.addAll(body.fields);
        request.files.addAll(body.files);
        request.headers.addAll(body.headers);
        request.headers.addAll(headerParams);
        final response = await _client.send(request);
        return Response.fromStream(response);
      }

      final msgBody = contentType == 'application/x-www-form-urlencoded'
        ? formParams
        : await serializeAsync(body);
      final nullableHeaderParams = headerParams.isEmpty ? null : headerParams;

      final request = AbortableRequest(method, uri, abortTrigger: abortTrigger);
      if (nullableHeaderParams != null) {
        request.headers.addAll(nullableHeaderParams);
      }
      if (msgBody is String && msgBody.isNotEmpty) {
        request.body = msgBody;
      } else if (msgBody is List<int> && msgBody.isNotEmpty) {
        request.bodyBytes = msgBody;
      } else if (msgBody is Map<String, String>) {
        request.bodyFields = msgBody;
      }
      final response = await _client.send(request);
      return Response.fromStream(response);
    } on SocketException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'Socket operation failed: $method $path',
        error,
        trace,
      );
    } on TlsException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'TLS/SSL communication failed: $method $path',
        error,
        trace,
      );
    } on IOException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'I/O operation failed: $method $path',
        error,
        trace,
      );
    } on ClientException catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'HTTP connection failed: $method $path',
        error,
        trace,
      );
    } on Exception catch (error, trace) {
      throw ApiException.withInner(
        HttpStatus.badRequest,
        'Exception occurred: $method $path',
        error,
        trace,
      );
    }
  }

  Future<dynamic> deserializeAsync(String value, String targetType, {bool growable = false,}) async =>
    // ignore: deprecated_member_use_from_same_package
    deserialize(value, targetType, growable: growable);

  @Deprecated('Scheduled for removal in OpenAPI Generator 6.x. Use deserializeAsync() instead.')
  dynamic deserialize(String value, String targetType, {bool growable = false,}) {
    // Remove all spaces. Necessary for regular expressions as well.
    targetType = targetType.replaceAll(' ', ''); // ignore: parameter_assignments

    // If the expected target type is String, nothing to do...
    return targetType == 'String'
      ? value
      : fromJson(json.decode(value), targetType, growable: growable);
  }

  // ignore: deprecated_member_use_from_same_package
  Future<String> serializeAsync(Object? value) async => serialize(value);

  @Deprecated('Scheduled for removal in OpenAPI Generator 6.x. Use serializeAsync() instead.')
  String serialize(Object? value) => value == null ? '' : json.encode(value);

  /// Returns a native instance of an OpenAPI class matching the [specified type][targetType].
  static dynamic fromJson(dynamic value, String targetType, {bool growable = false,}) {
    try {
      switch (targetType) {
        case 'String':
          return value is String ? value : value.toString();
        case 'int':
          return value is int ? value : int.parse('$value');
        case 'double':
          return value is double ? value : double.parse('$value');
        case 'bool':
          if (value is bool) {
            return value;
          }
          final valueString = '$value'.toLowerCase();
          return valueString == 'true' || valueString == '1';
        case 'DateTime':
          return value is DateTime ? value : DateTime.tryParse(value);
        case 'ActivityCreate':
          return ActivityCreate.fromJson(value);
        case 'ActivityList':
          return ActivityList.fromJson(value);
        case 'ActivityPage':
          return ActivityPage.fromJson(value);
        case 'ActivityResponse':
          return ActivityResponse.fromJson(value);
        case 'ActivityUpdate':
          return ActivityUpdate.fromJson(value);
        case 'AgeBand':
          return AgeBandTypeTransformer().decode(value);
        case 'Airport':
          return Airport.fromJson(value);
        case 'AirportList':
          return AirportList.fromJson(value);
        case 'Alternative':
          return Alternative.fromJson(value);
        case 'AlternativeResponse':
          return AlternativeResponse.fromJson(value);
        case 'Answer':
          return Answer.fromJson(value);
        case 'CabinClass':
          return CabinClass.fromJson(value);
        case 'CalculationMethod':
          return CalculationMethodTypeTransformer().decode(value);
        case 'CarFuel':
          return CarFuel.fromJson(value);
        case 'Category':
          return CategoryTypeTransformer().decode(value);
        case 'CategoryTotal':
          return CategoryTotal.fromJson(value);
        case 'Comparison':
          return Comparison.fromJson(value);
        case 'Condition':
          return Condition.fromJson(value);
        case 'ConsentDocument':
          return ConsentDocument.fromJson(value);
        case 'ConsentGrant':
          return ConsentGrant.fromJson(value);
        case 'ConsentListResponse':
          return ConsentListResponse.fromJson(value);
        case 'ConsentPurpose':
          return ConsentPurposeTypeTransformer().decode(value);
        case 'ConsentResponse':
          return ConsentResponse.fromJson(value);
        case 'ConsumptionUnit':
          return ConsumptionUnitTypeTransformer().decode(value);
        case 'DayFootprint':
          return DayFootprint.fromJson(value);
        case 'DeletionRequest':
          return DeletionRequest.fromJson(value);
        case 'DeletionResponse':
          return DeletionResponse.fromJson(value);
        case 'EntryProvenance':
          return EntryProvenanceTypeTransformer().decode(value);
        case 'ErrorBody':
          return ErrorBody.fromJson(value);
        case 'ErrorResponse':
          return ErrorResponse.fromJson(value);
        case 'EstimatedResult':
          return EstimatedResult.fromJson(value);
        case 'FactorReference':
          return FactorReference.fromJson(value);
        case 'FlightEntry':
          return FlightEntry.fromJson(value);
        case 'FlightResponse':
          return FlightResponse.fromJson(value);
        case 'Food':
          return Food.fromJson(value);
        case 'FoodBasis':
          return FoodBasisTypeTransformer().decode(value);
        case 'FoodCatalog':
          return FoodCatalog.fromJson(value);
        case 'FoodEntry':
          return FoodEntry.fromJson(value);
        case 'FoodEntryResponse':
          return FoodEntryResponse.fromJson(value);
        case 'FoodGroup':
          return FoodGroup.fromJson(value);
        case 'FoodUnit':
          return FoodUnitTypeTransformer().decode(value);
        case 'FootprintList':
          return FootprintList.fromJson(value);
        case 'Language':
          return LanguageTypeTransformer().decode(value);
        case 'LocalizedName':
          return LocalizedName.fromJson(value);
        case 'LocalizedText':
          return LocalizedText.fromJson(value);
        case 'Meal':
          return MealTypeTransformer().decode(value);
        case 'MissingResults':
          return MissingResults.fromJson(value);
        case 'Option':
          return Option.fromJson(value);
        case 'PreferencesResponse':
          return PreferencesResponse.fromJson(value);
        case 'PreferencesUpdate':
          return PreferencesUpdate.fromJson(value);
        case 'ProfileResponse':
          return ProfileResponse.fromJson(value);
        case 'ProfileUpdate':
          return ProfileUpdate.fromJson(value);
        case 'Question':
          return Question.fromJson(value);
        case 'QuestionType':
          return QuestionTypeTypeTransformer().decode(value);
        case 'ResponseSubmission':
          return ResponseSubmission.fromJson(value);
        case 'ResultStatus':
          return ResultStatusTypeTransformer().decode(value);
        case 'RoutineCreate':
          return RoutineCreate.fromJson(value);
        case 'RoutineList':
          return RoutineList.fromJson(value);
        case 'RoutineResponse':
          return RoutineResponse.fromJson(value);
        case 'RoutineTransport':
          return RoutineTransport.fromJson(value);
        case 'RoutineUpdate':
          return RoutineUpdate.fromJson(value);
        case 'Section':
          return Section.fromJson(value);
        case 'SourceReference':
          return SourceReference.fromJson(value);
        case 'StatusResponse':
          return StatusResponse.fromJson(value);
        case 'SurveyDefinition':
          return SurveyDefinition.fromJson(value);
        case 'SurveyResponse':
          return SurveyResponse.fromJson(value);
        case 'Theme':
          return ThemeTypeTransformer().decode(value);
        case 'TotalStatus':
          return TotalStatusTypeTransformer().decode(value);
        case 'TransportCatalog':
          return TransportCatalog.fromJson(value);
        case 'TransportEntry':
          return TransportEntry.fromJson(value);
        case 'TransportEntryResponse':
          return TransportEntryResponse.fromJson(value);
        case 'TransportKind':
          return TransportKindTypeTransformer().decode(value);
        case 'TransportMode':
          return TransportMode.fromJson(value);
        case 'UncomputableReason':
          return UncomputableReasonTypeTransformer().decode(value);
        default:
          dynamic match;
          if (value is List && (match = _regList.firstMatch(targetType)?.group(1)) != null) {
            return value
              .map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,))
              .toList(growable: growable);
          }
          if (value is Set && (match = _regSet.firstMatch(targetType)?.group(1)) != null) {
            return value
              .map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,))
              .toSet();
          }
          if (value is Map && (match = _regMap.firstMatch(targetType)?.group(1)) != null) {
            return Map<String, dynamic>.fromIterables(
              value.keys.cast<String>(),
              value.values.map<dynamic>((dynamic v) => fromJson(v, match, growable: growable,)),
            );
          }
      }
    } on Exception catch (error, trace) {
      throw ApiException.withInner(HttpStatus.internalServerError, 'Exception during deserialization.', error, trace,);
    }
    throw ApiException(HttpStatus.internalServerError, 'Could not find a suitable class for deserialization',);
  }
}

/// Primarily intended for use in an isolate.
class DeserializationMessage {
  const DeserializationMessage({
    required this.json,
    required this.targetType,
    this.growable = false,
  });

  /// The JSON value to deserialize.
  final String json;

  /// Target type to deserialize to.
  final String targetType;

  /// Whether to make deserialized lists or maps growable.
  final bool growable;
}

/// Primarily intended for use in an isolate.
Future<dynamic> decodeAsync(DeserializationMessage message) async {
  // Remove all spaces. Necessary for regular expressions as well.
  final targetType = message.targetType.replaceAll(' ', '');

  // If the expected target type is String, nothing to do...
  return targetType == 'String'
    ? message.json
    : json.decode(message.json);
}

/// Primarily intended for use in an isolate.
Future<dynamic> deserializeAsync(DeserializationMessage message) async {
  // Remove all spaces. Necessary for regular expressions as well.
  final targetType = message.targetType.replaceAll(' ', '');

  // If the expected target type is String, nothing to do...
  return targetType == 'String'
    ? message.json
    : ApiClient.fromJson(
        json.decode(message.json),
        targetType,
        growable: message.growable,
      );
}

/// Primarily intended for use in an isolate.
Future<String> serializeAsync(Object? value) async => value == null ? '' : json.encode(value);
