import 'package:carbonlite_api/api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/providers.dart';

/// Theme and language chosen on this device. They apply before sign-in too,
/// and are replaced by the account's saved values once those are loaded.
class DeviceSettings {
  const DeviceSettings({this.theme = api.Theme.system, this.locale});

  final api.Theme theme;

  /// Null follows the phone's language.
  final Locale? locale;

  ThemeMode get themeMode => switch (theme) {
    api.Theme.light => ThemeMode.light,
    api.Theme.dark => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}

class DeviceSettingsNotifier extends Notifier<DeviceSettings> {
  static const _themeKey = 'device.theme';
  static const _languageKey = 'device.language';

  @override
  DeviceSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final theme = api.Theme.values.firstWhere(
      (t) => t.toJson() == prefs.getString(_themeKey),
      orElse: () => api.Theme.system,
    );
    final language = prefs.getString(_languageKey);
    return DeviceSettings(
      theme: theme,
      locale: language == null ? null : Locale(language),
    );
  }

  Future<void> setTheme(api.Theme theme) async {
    state = DeviceSettings(theme: theme, locale: state.locale);
    await ref
        .read(sharedPreferencesProvider)
        .setString(_themeKey, theme.toJson());
  }

  Future<void> setLanguage(api.Language language) async {
    state = DeviceSettings(
      theme: state.theme,
      locale: Locale(language.toJson()),
    );
    await ref
        .read(sharedPreferencesProvider)
        .setString(_languageKey, language.toJson());
  }

  /// Forgets everything stored on this device (used on sign-out).
  Future<void> clear() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_themeKey);
    await prefs.remove(_languageKey);
    state = const DeviceSettings();
  }
}

final deviceSettingsProvider =
    NotifierProvider<DeviceSettingsNotifier, DeviceSettings>(
      DeviceSettingsNotifier.new,
    );
