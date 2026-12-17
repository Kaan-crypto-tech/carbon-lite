//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class OnboardingApi {
  OnboardingApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Get Current Response
  ///
  /// The latest submitted answers. 404 until the survey has been completed.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getCurrentResponseWithHttpInfo({ Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/onboarding/responses/current';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Get Current Response
  ///
  /// The latest submitted answers. 404 until the survey has been completed.
  Future<SurveyResponse?> getCurrentResponse({ Future<void>? abortTrigger, }) async {
    final response = await getCurrentResponseWithHttpInfo(abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SurveyResponse',) as SurveyResponse;
    
    }
    return null;
  }

  /// Get Definition
  ///
  /// The current published survey with its questions in Turkish and English.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getDefinitionWithHttpInfo({ Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/onboarding/definition';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Get Definition
  ///
  /// The current published survey with its questions in Turkish and English.
  Future<SurveyDefinition?> getDefinition({ Future<void>? abortTrigger, }) async {
    final response = await getDefinitionWithHttpInfo(abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SurveyDefinition',) as SurveyDefinition;
    
    }
    return null;
  }

  /// Submit Response
  ///
  /// Submit answers to every asked question; \"unknown\" is a valid answer.  The submission becomes the current answers. Earlier ones are kept.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [ResponseSubmission] responseSubmission (required):
  Future<Response> submitResponseWithHttpInfo(ResponseSubmission responseSubmission, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/onboarding/responses';

    // ignore: prefer_final_locals
    Object? postBody = responseSubmission;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Submit Response
  ///
  /// Submit answers to every asked question; \"unknown\" is a valid answer.  The submission becomes the current answers. Earlier ones are kept.
  ///
  /// Parameters:
  ///
  /// * [ResponseSubmission] responseSubmission (required):
  Future<SurveyResponse?> submitResponse(ResponseSubmission responseSubmission, { Future<void>? abortTrigger, }) async {
    final response = await submitResponseWithHttpInfo(responseSubmission, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SurveyResponse',) as SurveyResponse;
    
    }
    return null;
  }
}
