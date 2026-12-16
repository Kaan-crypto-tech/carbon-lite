import 'package:carbonlite_api/api.dart' as api;

/// A value that was set on purpose, including an explicit null.
///
/// The generated request classes write every unset field as null, which would
/// clear data or be rejected. These adapters send only what was set, so that
/// "left out" and "set to null" stay different (docs/API.md, section 2).
class Patch<T> {
  const Patch(this.value);

  final T value;
}

class ProfilePatch extends api.ProfileUpdate {
  ProfilePatch({
    required super.expectedRevision,
    this.languageValue,
    this.countryCodeValue,
    this.cityValue,
    this.timezoneValue,
    this.ageBandValue,
  });

  final Patch<api.Language>? languageValue;
  final Patch<String>? countryCodeValue;
  final Patch<String?>? cityValue;
  final Patch<String>? timezoneValue;
  final Patch<api.AgeBand>? ageBandValue;

  @override
  Map<String, dynamic> toJson() => {
    'expected_revision': expectedRevision,
    if (languageValue != null) 'language': languageValue!.value.toJson(),
    if (countryCodeValue != null) 'country_code': countryCodeValue!.value,
    if (cityValue != null) 'city': cityValue!.value,
    if (timezoneValue != null) 'timezone': timezoneValue!.value,
    if (ageBandValue != null) 'age_band': ageBandValue!.value.toJson(),
  };
}

class PreferencesPatch extends api.PreferencesUpdate {
  PreferencesPatch({
    required super.expectedRevision,
    this.themeValue,
    this.reminderEnabledValue,
    this.reminderWeekdayValue,
    this.reminderTimeValue,
  });

  final Patch<api.Theme>? themeValue;
  final Patch<bool>? reminderEnabledValue;

  /// ISO weekday, 1 = Monday.
  final Patch<int?>? reminderWeekdayValue;

  /// Local time as HH:mm:ss.
  final Patch<String?>? reminderTimeValue;

  @override
  Map<String, dynamic> toJson() => {
    'expected_revision': expectedRevision,
    if (themeValue != null) 'theme': themeValue!.value.toJson(),
    if (reminderEnabledValue != null)
      'reminder_enabled': reminderEnabledValue!.value,
    if (reminderWeekdayValue != null)
      'reminder_weekday': reminderWeekdayValue!.value,
    if (reminderTimeValue != null) 'reminder_time': reminderTimeValue!.value,
  };
}
