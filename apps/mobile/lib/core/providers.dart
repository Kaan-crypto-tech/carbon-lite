import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api/account_repository.dart';
import 'api/api_gateway.dart';
import 'api/consumption_repository.dart';
import 'api/onboarding_repository.dart';
import 'api/routine_repository.dart';
import 'auth/auth_repository.dart';
import 'config.dart';

/// These three are overridden once at start-up (and replaced by fakes in tests).
final appConfigProvider = Provider<AppConfig>(
  (ref) => throw StateError('appConfigProvider was not overridden'),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => throw StateError('authRepositoryProvider was not overridden'),
);

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError('sharedPreferencesProvider was not overridden'),
);

final apiGatewayProvider = Provider<ApiGateway>(
  (ref) => ApiGateway(
    baseUrl: ref.watch(appConfigProvider).apiBaseUrl,
    auth: ref.watch(authRepositoryProvider),
  ),
);

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => ApiAccountRepository(ref.watch(apiGatewayProvider)),
);

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => ApiOnboardingRepository(ref.watch(apiGatewayProvider)),
);

final consumptionRepositoryProvider = Provider<ConsumptionRepository>(
  (ref) => ApiConsumptionRepository(ref.watch(apiGatewayProvider)),
);

final routineRepositoryProvider = Provider<RoutineRepository>(
  (ref) => ApiRoutineRepository(ref.watch(apiGatewayProvider)),
);

/// The session, or null when signed out. The router listens to this.
final sessionProvider = StreamProvider<AuthSession?>(
  (ref) => ref.watch(authRepositoryProvider).sessionChanges,
);

typedef ProfileState = ({
  api.ProfileResponse profile,
  api.PreferencesResponse preferences,
});
