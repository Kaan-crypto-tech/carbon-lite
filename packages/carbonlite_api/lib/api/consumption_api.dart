//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ConsumptionApi {
  ConsumptionApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Create Activity
  ///
  /// Log a food for today or one of the seven days before it.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [ActivityCreate] activityCreate (required):
  Future<Response> createActivityWithHttpInfo(ActivityCreate activityCreate, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/consumption';

    // ignore: prefer_final_locals
    Object? postBody = activityCreate;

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

  /// Create Activity
  ///
  /// Log a food for today or one of the seven days before it.
  ///
  /// Parameters:
  ///
  /// * [ActivityCreate] activityCreate (required):
  Future<ActivityResponse?> createActivity(ActivityCreate activityCreate, { Future<void>? abortTrigger, }) async {
    final response = await createActivityWithHttpInfo(activityCreate, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ActivityResponse',) as ActivityResponse;
    
    }
    return null;
  }

  /// Delete Activity
  ///
  /// Delete an entry of any age, with its history and results.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] activityId (required):
  ///
  /// * [String] operationId (required):
  ///
  /// * [int] expectedRevision (required):
  Future<Response> deleteActivityWithHttpInfo(String activityId, String operationId, int expectedRevision, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/consumption/{activity_id}'
      .replaceAll('{activity_id}', activityId);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'operation_id', operationId));
      queryParams.addAll(_queryParams('', 'expected_revision', expectedRevision));

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Delete Activity
  ///
  /// Delete an entry of any age, with its history and results.
  ///
  /// Parameters:
  ///
  /// * [String] activityId (required):
  ///
  /// * [String] operationId (required):
  ///
  /// * [int] expectedRevision (required):
  Future<void> deleteActivity(String activityId, String operationId, int expectedRevision, { Future<void>? abortTrigger, }) async {
    final response = await deleteActivityWithHttpInfo(activityId, operationId, expectedRevision, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// List Activities
  ///
  /// The user's entries in a period, newest first.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [DateTime] startDate (required):
  ///
  /// * [DateTime] endDate (required):
  ///   Exclusive. At most 31 days after the start.
  Future<Response> listActivitiesWithHttpInfo(DateTime startDate, DateTime endDate, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/consumption';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

      queryParams.addAll(_queryParams('', 'start_date', startDate));
      queryParams.addAll(_queryParams('', 'end_date', endDate));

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

  /// List Activities
  ///
  /// The user's entries in a period, newest first.
  ///
  /// Parameters:
  ///
  /// * [DateTime] startDate (required):
  ///
  /// * [DateTime] endDate (required):
  ///   Exclusive. At most 31 days after the start.
  Future<ActivityList?> listActivities(DateTime startDate, DateTime endDate, { Future<void>? abortTrigger, }) async {
    final response = await listActivitiesWithHttpInfo(startDate, endDate, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ActivityList',) as ActivityList;
    
    }
    return null;
  }

  /// List History
  ///
  /// All of the user's entries, however old, newest day first.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [Category] category:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<Response> listHistoryWithHttpInfo({ Category? category, String? cursor, int? limit, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/consumption/history';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (category != null) {
      queryParams.addAll(_queryParams('', 'category', category));
    }
    if (cursor != null) {
      queryParams.addAll(_queryParams('', 'cursor', cursor));
    }
    if (limit != null) {
      queryParams.addAll(_queryParams('', 'limit', limit));
    }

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

  /// List History
  ///
  /// All of the user's entries, however old, newest day first.
  ///
  /// Parameters:
  ///
  /// * [Category] category:
  ///
  /// * [String] cursor:
  ///
  /// * [int] limit:
  Future<ActivityPage?> listHistory({ Category? category, String? cursor, int? limit, Future<void>? abortTrigger, }) async {
    final response = await listHistoryWithHttpInfo(category: category, cursor: cursor, limit: limit, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ActivityPage',) as ActivityPage;
    
    }
    return null;
  }

  /// Update Activity
  ///
  /// Correct an entry of the last seven days and calculate it again.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] activityId (required):
  ///
  /// * [ActivityUpdate] activityUpdate (required):
  Future<Response> updateActivityWithHttpInfo(String activityId, ActivityUpdate activityUpdate, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/consumption/{activity_id}'
      .replaceAll('{activity_id}', activityId);

    // ignore: prefer_final_locals
    Object? postBody = activityUpdate;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PATCH',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Update Activity
  ///
  /// Correct an entry of the last seven days and calculate it again.
  ///
  /// Parameters:
  ///
  /// * [String] activityId (required):
  ///
  /// * [ActivityUpdate] activityUpdate (required):
  Future<ActivityResponse?> updateActivity(String activityId, ActivityUpdate activityUpdate, { Future<void>? abortTrigger, }) async {
    final response = await updateActivityWithHttpInfo(activityId, activityUpdate, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ActivityResponse',) as ActivityResponse;
    
    }
    return null;
  }
}
