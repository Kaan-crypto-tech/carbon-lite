import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/profile_controller.dart';
import '../core/providers.dart';
import '../features/auth/age_gate_page.dart';
import '../features/auth/sign_in_page.dart';
import '../features/auth/sign_up_page.dart';
import '../features/auth/verify_code_page.dart';
import '../features/auth/welcome_page.dart';
import '../features/home/home_tab.dart';
import '../features/log/entry_template.dart';
import '../features/log/food_entry_page.dart';
import '../features/log/history_page.dart';
import '../features/log/log_tab.dart';
import '../features/log/pending_page.dart';
import '../features/log/pending_queue.dart';
import '../features/log/routine_page.dart';
import '../features/log/routines_page.dart';
import '../features/log/trip_entry_page.dart';
import '../features/onboarding/setup_page.dart';
import '../features/placeholders/placeholder_page.dart';
import '../features/profile/consents_page.dart';
import '../features/profile/edit_profile_page.dart';
import '../features/profile/profile_tab.dart';
import '../features/shell/app_shell.dart';
import '../features/survey/survey_page.dart';
import '../features/survey/survey_providers.dart';
import '../l10n/app_localizations.dart';

const _signedOutPaths = {'/welcome', '/age', '/sign-up', '/sign-in', '/verify'};

/// Where a user must be, given the session and the profile. Pure, so it can be
/// tested without a widget tree.
String? decideRedirect({
  required String location,
  required bool sessionLoading,
  required bool signedIn,
  required bool profileLoading,
  required bool? profileComplete,
  required bool? surveyComplete,
}) {
  final path = Uri.parse(location).path;
  if (sessionLoading) return path == '/splash' ? null : '/splash';
  if (!signedIn) return _signedOutPaths.contains(path) ? null : '/welcome';
  if (profileLoading || profileComplete == null) {
    return path == '/splash' ? null : '/splash';
  }
  if (!profileComplete) return path == '/setup' ? null : '/setup';
  if (surveyComplete == null) return path == '/splash' ? null : '/splash';
  // The first survey is required: every question offers "I don't know", so
  // nobody is stuck, but nobody reaches the app without answering.
  if (!surveyComplete) return path == '/survey' ? null : '/survey';
  if (_signedOutPaths.contains(path) ||
      path == '/splash' ||
      path == '/setup' ||
      path == '/survey') {
    return '/home';
  }
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  // The router re-evaluates its redirect whenever this notifier fires.
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.listen(profileControllerProvider, (_, _) => refresh.value++);
  ref.listen(surveyStatusProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final profile = ref.read(profileControllerProvider);
      final data = profile.value;
      final survey = ref.read(surveyStatusProvider);
      return decideRedirect(
        location: state.uri.toString(),
        sessionLoading: session.isLoading && !session.hasValue,
        signedIn: session.value != null,
        profileLoading: profile.isLoading,
        profileComplete: profile.hasError
            // A failed load keeps the user on the Profile tab with a retry.
            ? true
            : data == null
            ? null
            : isProfileComplete(data.profile),
        surveyComplete: survey.hasError
            // The survey page shows the failure and a retry.
            ? false
            : survey.isLoading
            ? null
            : survey.value?.completed,
      );
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const _Splash()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomePage()),
      GoRoute(path: '/age', builder: (_, _) => const AgeGatePage()),
      GoRoute(path: '/sign-up', builder: (_, _) => const SignUpPage()),
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInPage()),
      GoRoute(
        path: '/verify',
        builder: (_, state) =>
            VerifyCodePage(email: state.uri.queryParameters['email'] ?? ''),
      ),
      GoRoute(path: '/setup', builder: (_, _) => const SetupPage()),
      GoRoute(path: '/survey', builder: (_, _) => const SurveyPage()),
      GoRoute(
        path: '/profile/habits',
        builder: (_, _) => const SurveyPage(update: true),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (_, _) => const EditProfilePage(),
      ),
      GoRoute(
        path: '/log/food',
        // A stored entry is corrected; a template starts a new one.
        builder: (_, state) => switch (state.extra) {
          final api.ActivityResponse entry => FoodEntryPage(entry: entry),
          final PendingEntry pending => FoodEntryPage(pending: pending),
          final EntryTemplate template => FoodEntryPage(template: template),
          _ => const FoodEntryPage(),
        },
      ),
      GoRoute(path: '/log/pending', builder: (_, _) => const PendingPage()),
      GoRoute(path: '/log/history', builder: (_, _) => const HistoryPage()),
      GoRoute(
        path: '/log/trip',
        builder: (_, state) => switch (state.extra) {
          final api.ActivityResponse entry => TripEntryPage(entry: entry),
          final PendingEntry pending => TripEntryPage(pending: pending),
          final EntryTemplate template => TripEntryPage(template: template),
          _ => const TripEntryPage(),
        },
      ),
      GoRoute(path: '/log/favourites', builder: (_, _) => const RoutinesPage()),
      GoRoute(
        path: '/log/routine',
        builder: (_, state) => switch (state.extra) {
          final api.RoutineResponse routine => RoutinePage(routine: routine),
          final EntryTemplate template => RoutinePage(template: template),
          // Reached only from the two above.
          _ => const RoutinesPage(),
        },
      ),
      GoRoute(
        path: '/profile/consents',
        builder: (_, _) => const ConsentsPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, _) => const HomeTab()),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/log', builder: (_, _) => const LogTab())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/analytics',
                builder: (context, _) {
                  final l10n = AppLocalizations.of(context);
                  return PlaceholderPage(
                    icon: Icons.insights_outlined,
                    title: l10n.placeholderAnalyticsTitle,
                    body: l10n.placeholderAnalyticsBody,
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/recommendations',
                builder: (context, _) {
                  final l10n = AppLocalizations.of(context);
                  return PlaceholderPage(
                    icon: Icons.lightbulb_outline,
                    title: l10n.placeholderRecommendationsTitle,
                    body: l10n.placeholderRecommendationsBody,
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/profile', builder: (_, _) => const ProfileTab()),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
