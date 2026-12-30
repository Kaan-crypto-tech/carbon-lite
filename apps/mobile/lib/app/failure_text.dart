import 'package:material_ui/material_ui.dart';

import '../core/failure.dart';
import '../l10n/app_localizations.dart';

/// Text for a failure in the user's language. Server text is never shown.
String failureText(AppLocalizations l10n, AppFailure failure) =>
    switch (failure.kind) {
      FailureKind.network => l10n.errorNetwork,
      FailureKind.unauthenticated => l10n.errorUnauthenticated,
      FailureKind.invalidCredentials => l10n.errorInvalidCredentials,
      FailureKind.emailNotConfirmed => l10n.errorEmailNotConfirmed,
      FailureKind.invalidCode => l10n.errorInvalidCode,
      FailureKind.weakPassword => l10n.errorWeakPassword,
      FailureKind.rateLimited => l10n.errorRateLimited,
      FailureKind.conflict => l10n.errorConflict,
      FailureKind.alreadySaved => l10n.errorAlreadySaved,
      FailureKind.duplicateConsumption => l10n.errorDuplicateConsumption,
      FailureKind.editWindowClosed => l10n.errorEditWindowClosed,
      FailureKind.limitReached => l10n.errorRoutineLimit,
      FailureKind.notFound => l10n.errorNotFound,
      FailureKind.validation => l10n.errorValidation,
      FailureKind.unavailable => l10n.errorUnavailable,
      FailureKind.cancelled => l10n.errorCancelled,
      FailureKind.notConfigured => l10n.errorNotConfigured,
      FailureKind.other => l10n.errorOther,
    };

/// An error message that screen readers announce when it appears.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner(this.failure, {super.key});

  final AppFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: scheme.error),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, color: scheme.error),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(failureText(l10n, failure)),
                  if (failure.requestId != null)
                    Text(
                      l10n.errorReference(failure.requestId!),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
