import 'package:carbonlite_api/api.dart' as api;

import '../failure.dart';
import 'api_gateway.dart';

/// The onboarding survey (docs/API.md, onboarding endpoints).
abstract class OnboardingRepository {
  /// The survey version currently in use.
  Future<api.SurveyDefinition> getDefinition();

  /// The latest submitted response, or null before the first submission.
  Future<api.SurveyResponse?> getCurrentResponse();

  /// Submits a complete set of answers. A newer submission supersedes the
  /// earlier one; the earlier one is kept (REQ-LOG-003).
  Future<api.SurveyResponse> submit(
    String definitionId,
    List<api.Answer> answers,
  );
}

class ApiOnboardingRepository implements OnboardingRepository {
  ApiOnboardingRepository(this._gateway);

  final ApiGateway _gateway;

  @override
  Future<api.SurveyDefinition> getDefinition() =>
      _gateway.call(() => _gateway.onboarding.getDefinition());

  @override
  Future<api.SurveyResponse?> getCurrentResponse() async {
    try {
      return await _gateway.call(
        () => _gateway.onboarding.getCurrentResponse(),
      );
    } on AppFailure catch (failure) {
      // 404 means "not submitted yet", which is a normal state.
      if (failure.statusCode == 404) return null;
      rethrow;
    }
  }

  @override
  Future<api.SurveyResponse> submit(
    String definitionId,
    List<api.Answer> answers,
  ) => _gateway.call(
    () => _gateway.onboarding.submitResponse(
      api.ResponseSubmission(definitionId: definitionId, answers: answers),
    ),
  );
}
