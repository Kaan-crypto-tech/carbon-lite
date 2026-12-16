import 'package:country_picker/country_picker.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' as legacy;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/profile_controller.dart';
import '../l10n/app_localizations.dart';
import 'device_settings.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class CarbonLiteApp extends ConsumerWidget {
  const CarbonLiteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The account's saved theme and language replace the device values.
    ref.listen(profileControllerProvider, (_, next) {
      // While reloading, Riverpod still holds the previous account's data.
      // Applying it would carry one account's settings over to the next.
      if (next.isLoading) return;
      final data = next.value;
      if (data == null) return;
      final settings = ref.read(deviceSettingsProvider.notifier);
      settings.setTheme(data.preferences.theme);
      final language = data.profile.language;
      if (language != null) settings.setLanguage(language);
    });
    final settings = ref.watch(deviceSettingsProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        CountryLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        legacy.GlobalWidgetsLocalizations.delegate,
        // country_picker is built on flutter/material.dart, whose
        // MaterialLocalizations is a different type from material_ui's.
        // ignore: deprecated_member_use
        legacy.GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
