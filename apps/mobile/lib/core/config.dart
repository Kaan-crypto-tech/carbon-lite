/// Build-time settings, passed with --dart-define. Values are public by design:
/// never put a secret key here, because it would be readable in the app.
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    required this.supabaseUrl,
    required this.supabasePublishableKey,
    this.googleWebClientId,
  });

  factory AppConfig.fromEnvironment({required bool release}) =>
      AppConfig.parse(const {
        'API_BASE_URL': String.fromEnvironment('API_BASE_URL'),
        'SUPABASE_URL': String.fromEnvironment('SUPABASE_URL'),
        'SUPABASE_PUBLISHABLE_KEY': String.fromEnvironment(
          'SUPABASE_PUBLISHABLE_KEY',
        ),
        'GOOGLE_WEB_CLIENT_ID': String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'),
      }, release: release);

  /// Checks the settings. Errors name the setting, never its value.
  factory AppConfig.parse(Map<String, String> values, {required bool release}) {
    final missing = [
      for (final name in const [
        'API_BASE_URL',
        'SUPABASE_URL',
        'SUPABASE_PUBLISHABLE_KEY',
      ])
        if ((values[name] ?? '').isEmpty) name,
    ];
    if (missing.isNotEmpty) {
      throw StateError('Missing build settings: ${missing.join(', ')}');
    }
    for (final name in const ['API_BASE_URL', 'SUPABASE_URL']) {
      final uri = Uri.tryParse(values[name]!);
      final valid =
          uri != null &&
          uri.hasAuthority &&
          (uri.scheme == 'https' || uri.scheme == 'http');
      if (!valid) {
        throw StateError('$name must be an http(s) address');
      }
      if (release && uri.scheme != 'https') {
        throw StateError('$name must use https in a release build');
      }
    }
    final google = values['GOOGLE_WEB_CLIENT_ID'];
    return AppConfig(
      apiBaseUrl: values['API_BASE_URL']!.replaceAll(RegExp(r'/+$'), ''),
      supabaseUrl: values['SUPABASE_URL']!.replaceAll(RegExp(r'/+$'), ''),
      supabasePublishableKey: values['SUPABASE_PUBLISHABLE_KEY']!,
      googleWebClientId: google == null || google.isEmpty ? null : google,
    );
  }

  final String apiBaseUrl;
  final String supabaseUrl;
  final String supabasePublishableKey;

  /// Null when Google sign-in is not set up for this build.
  final String? googleWebClientId;
}
