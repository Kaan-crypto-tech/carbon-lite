import 'dart:convert';

import 'package:carbonlite_api/api.dart' as api;

enum FailureKind {
  network,
  unauthenticated,
  invalidCredentials,
  emailNotConfirmed,
  invalidCode,
  weakPassword,
  rateLimited,
  conflict,

  /// A retry whose first attempt had already reached the server.
  alreadySaved,
  duplicateConsumption,
  editWindowClosed,
  notFound,
  limitReached,
  validation,
  unavailable,
  cancelled,
  notConfigured,
  other,
}

/// Every error the UI can show. It carries stable codes, never server text.
class AppFailure implements Exception {
  const AppFailure(
    this.kind, {
    this.code = 'UNKNOWN',
    this.statusCode,
    this.requestId,
    this.details,
  });

  /// Builds a failure from the shared error envelope (docs/API.md, section 8).
  factory AppFailure.fromApi(api.ApiException exception) {
    if (exception.innerException != null) {
      return const AppFailure(FailureKind.network, code: 'NETWORK');
    }
    var code = 'UNKNOWN';
    String? requestId;
    Map<String, dynamic>? details;
    try {
      final body = jsonDecode(exception.message ?? '');
      final error = (body as Map<String, dynamic>)['error'];
      if (error is Map<String, dynamic>) {
        code = error['code'] is String ? error['code'] as String : code;
        requestId = error['request_id'] as String?;
        final rawDetails = error['details'];
        if (rawDetails is Map<String, dynamic>) details = rawDetails;
      }
    } on Object {
      // A body that is not the envelope (for example from a proxy).
    }
    return AppFailure(
      _kindFor(code, exception.code),
      code: code,
      statusCode: exception.code,
      requestId: requestId,
      details: details,
    );
  }

  static const network = AppFailure(FailureKind.network, code: 'NETWORK');
  static const unknown = AppFailure(FailureKind.other);

  static FailureKind _kindFor(String code, int status) {
    switch (code) {
      case 'AUTH_REQUIRED':
        return FailureKind.unauthenticated;
      case 'REVISION_CONFLICT':
      case 'CONSENT_DOCUMENT_OUTDATED':
      case 'SURVEY_DEFINITION_OUTDATED':
        return FailureKind.conflict;
      case 'IDEMPOTENCY_CONFLICT':
      case 'ROUTINE_ALREADY_LOGGED':
        return FailureKind.alreadySaved;
      case 'DUPLICATE_CONSUMPTION':
        return FailureKind.duplicateConsumption;
      case 'EDIT_WINDOW_CLOSED':
        return FailureKind.editWindowClosed;
      case 'ROUTINE_LIMIT_REACHED':
        return FailureKind.limitReached;
      case 'NOT_FOUND':
        return FailureKind.notFound;
      case 'VALIDATION_ERROR':
      case 'INVALID_REQUEST':
        return FailureKind.validation;
      case 'SERVICE_UNAVAILABLE':
        return FailureKind.unavailable;
      case 'RATE_LIMITED':
        return FailureKind.rateLimited;
      case 'CONSENT_NOT_AVAILABLE':
        return FailureKind.other;
    }
    if (status == 401) return FailureKind.unauthenticated;
    if (status == 503 || status == 502 || status == 504) {
      return FailureKind.unavailable;
    }
    return FailureKind.other;
  }

  final FailureKind kind;
  final String code;
  final int? statusCode;
  final String? requestId;
  final Map<String, dynamic>? details;

  /// The revision to reload after a conflict, when the server reported it.
  int? get currentRevision => details?['current_revision'] as int?;

  /// The entry that already covers this food and day, when reported.
  String? get existingActivityId => details?['existing_activity_id'] as String?;

  @override
  String toString() => 'AppFailure($kind, $code)';
}
