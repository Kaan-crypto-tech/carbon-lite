//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class RoutinesApi {
  RoutinesApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Create Routine
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [RoutineCreate] routineCreate (required):
  Future<Response> createRoutineWithHttpInfo(RoutineCreate routineCreate, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/routines';

    // ignore: prefer_final_locals
    Object? postBody = routineCreate;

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

  /// Create Routine
  ///
  /// Parameters:
  ///
  /// * [RoutineCreate] routineCreate (required):
  Future<RoutineResponse?> createRoutine(RoutineCreate routineCreate, { Future<void>? abortTrigger, }) async {
    final response = await createRoutineWithHttpInfo(routineCreate, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RoutineResponse',) as RoutineResponse;
    
    }
    return null;
  }

  /// Delete Routine
  ///
  /// Delete the routine. Entries logged from it stay.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] routineId (required):
  ///
  /// * [String] operationId (required):
  ///
  /// * [int] expectedRevision (required):
  Future<Response> deleteRoutineWithHttpInfo(String routineId, String operationId, int expectedRevision, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/routines/{routine_id}'
      .replaceAll('{routine_id}', routineId);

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

  /// Delete Routine
  ///
  /// Delete the routine. Entries logged from it stay.
  ///
  /// Parameters:
  ///
  /// * [String] routineId (required):
  ///
  /// * [String] operationId (required):
  ///
  /// * [int] expectedRevision (required):
  Future<void> deleteRoutine(String routineId, String operationId, int expectedRevision, { Future<void>? abortTrigger, }) async {
    final response = await deleteRoutineWithHttpInfo(routineId, operationId, expectedRevision, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// List Routines
  ///
  /// The user's favourites and routines by name. None of them is an entry.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listRoutinesWithHttpInfo({ Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/routines';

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

  /// List Routines
  ///
  /// The user's favourites and routines by name. None of them is an entry.
  Future<RoutineList?> listRoutines({ Future<void>? abortTrigger, }) async {
    final response = await listRoutinesWithHttpInfo(abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RoutineList',) as RoutineList;
    
    }
    return null;
  }

  /// Update Routine
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] routineId (required):
  ///
  /// * [RoutineUpdate] routineUpdate (required):
  Future<Response> updateRoutineWithHttpInfo(String routineId, RoutineUpdate routineUpdate, { Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/routines/{routine_id}'
      .replaceAll('{routine_id}', routineId);

    // ignore: prefer_final_locals
    Object? postBody = routineUpdate;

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

  /// Update Routine
  ///
  /// Parameters:
  ///
  /// * [String] routineId (required):
  ///
  /// * [RoutineUpdate] routineUpdate (required):
  Future<RoutineResponse?> updateRoutine(String routineId, RoutineUpdate routineUpdate, { Future<void>? abortTrigger, }) async {
    final response = await updateRoutineWithHttpInfo(routineId, routineUpdate, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'RoutineResponse',) as RoutineResponse;
    
    }
    return null;
  }
}
