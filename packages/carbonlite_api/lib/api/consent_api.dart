//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class ConsentApi {
  ConsentApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Grant Consent
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [ConsentPurpose] purpose (required):
  ///
  /// * [ConsentGrant] consentGrant (required):
  ///
  /// * [Language] locale:
  Future<Response> grantConsentWithHttpInfo(ConsentPurpose purpose, ConsentGrant consentGrant, { Language? locale, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/consents/{purpose}/grant'
      .replaceAll('{purpose}', purpose.toString());

    // ignore: prefer_final_locals
    Object? postBody = consentGrant;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (locale != null) {
      queryParams.addAll(_queryParams('', 'locale', locale));
    }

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

  /// Grant Consent
  ///
  /// Parameters:
  ///
  /// * [ConsentPurpose] purpose (required):
  ///
  /// * [ConsentGrant] consentGrant (required):
  ///
  /// * [Language] locale:
  Future<ConsentResponse?> grantConsent(ConsentPurpose purpose, ConsentGrant consentGrant, { Language? locale, Future<void>? abortTrigger, }) async {
    final response = await grantConsentWithHttpInfo(purpose, consentGrant, locale: locale, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ConsentResponse',) as ConsentResponse;
    
    }
    return null;
  }

  /// List Consents
  ///
  /// List every purpose. The locale selects the language of the consent texts.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [Language] locale:
  Future<Response> listConsentsWithHttpInfo({ Language? locale, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/consents';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (locale != null) {
      queryParams.addAll(_queryParams('', 'locale', locale));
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

  /// List Consents
  ///
  /// List every purpose. The locale selects the language of the consent texts.
  ///
  /// Parameters:
  ///
  /// * [Language] locale:
  Future<ConsentListResponse?> listConsents({ Language? locale, Future<void>? abortTrigger, }) async {
    final response = await listConsentsWithHttpInfo(locale: locale, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ConsentListResponse',) as ConsentListResponse;
    
    }
    return null;
  }

  /// Withdraw Consent
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [ConsentPurpose] purpose (required):
  ///
  /// * [Language] locale:
  Future<Response> withdrawConsentWithHttpInfo(ConsentPurpose purpose, { Language? locale, Future<void>? abortTrigger, }) async {
    // ignore: prefer_const_declarations
    final path = r'/v1/consents/{purpose}/withdraw'
      .replaceAll('{purpose}', purpose.toString());

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (locale != null) {
      queryParams.addAll(_queryParams('', 'locale', locale));
    }

    const contentTypes = <String>[];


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

  /// Withdraw Consent
  ///
  /// Parameters:
  ///
  /// * [ConsentPurpose] purpose (required):
  ///
  /// * [Language] locale:
  Future<ConsentResponse?> withdrawConsent(ConsentPurpose purpose, { Language? locale, Future<void>? abortTrigger, }) async {
    final response = await withdrawConsentWithHttpInfo(purpose, locale: locale, abortTrigger: abortTrigger,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ConsentResponse',) as ConsentResponse;
    
    }
    return null;
  }
}
