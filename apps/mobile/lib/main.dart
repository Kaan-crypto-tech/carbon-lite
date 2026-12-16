import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/auth/secure_session_storage.dart';
import 'core/auth/supabase_auth_repository.dart';
import 'core/config.dart';
import 'core/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment(release: kReleaseMode);
  await Supabase.initialize(
    url: config.supabaseUrl,
    publishableKey: config.supabasePublishableKey,
    authOptions: FlutterAuthClientOptions(localStorage: SecureSessionStorage()),
  );
  final preferences = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      // Failed requests are reported to the user, not silently repeated.
      retry: (_, _) => null,
      overrides: [
        appConfigProvider.overrideWithValue(config),
        sharedPreferencesProvider.overrideWithValue(preferences),
        authRepositoryProvider.overrideWithValue(
          SupabaseAuthRepository(
            Supabase.instance.client,
            googleWebClientId: config.googleWebClientId,
          ),
        ),
      ],
      child: const CarbonLiteApp(),
    ),
  );
}
