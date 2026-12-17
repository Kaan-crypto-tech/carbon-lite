import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'survey_draft.dart';

final surveyDraftStoreProvider = Provider<SurveyDraftStore>(
  (ref) => SecureSurveyDraftStore(),
);

/// Whether the signed-in user has submitted the onboarding survey.
class SurveyStatus {
  const SurveyStatus(this.current);

  /// The latest submission, or null before the first one.
  final api.SurveyResponse? current;

  bool get completed => current != null;
}

/// Null while signed out. The router keeps the user in the survey until it
/// has been submitted once (REQ-CORE-001).
class SurveyStatusController extends AsyncNotifier<SurveyStatus?> {
  @override
  Future<SurveyStatus?> build() async {
    // Only a different user reloads; a token renewal must not.
    final userId = await ref.watch(
      sessionProvider.selectAsync((session) => session?.userId),
    );
    if (userId == null) return null;
    final current = await ref
        .read(onboardingRepositoryProvider)
        .getCurrentResponse();
    return SurveyStatus(current);
  }

  void submitted(api.SurveyResponse response) =>
      state = AsyncData(SurveyStatus(response));
}

final surveyStatusProvider =
    AsyncNotifierProvider<SurveyStatusController, SurveyStatus?>(
      SurveyStatusController.new,
    );
