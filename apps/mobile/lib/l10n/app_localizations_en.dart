// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'CarbonLite';

  @override
  String get tabHome => 'Home';

  @override
  String get tabLog => 'Log';

  @override
  String get tabAnalytics => 'Analytics';

  @override
  String get tabRecommendations => 'Tips';

  @override
  String get tabProfile => 'Profile';

  @override
  String get placeholderHomeTitle => 'Your footprint overview';

  @override
  String get placeholderHomeBody =>
      'Nothing is calculated yet. Logging food and transport arrives in a later release, and this page will only show numbers that come from your own entries.';

  @override
  String get placeholderLogTitle => 'Activity log';

  @override
  String get placeholderLogBody =>
      'You will be able to record meals and trips here in a later release.';

  @override
  String get placeholderAnalyticsTitle => 'Analytics';

  @override
  String get placeholderAnalyticsBody =>
      'Charts need your logged activity. Until then there is nothing to show, and we do not show made-up numbers.';

  @override
  String get placeholderRecommendationsTitle => 'Recommendations';

  @override
  String get placeholderRecommendationsBody =>
      'Suggestions are based on your own history, so they start after you have logged some activity.';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get continueAction => 'Continue';

  @override
  String get back => 'Back';

  @override
  String get errorNetwork =>
      'Could not reach the server. Check your connection and try again.';

  @override
  String get errorUnauthenticated =>
      'Your session has ended. Please sign in again.';

  @override
  String get errorInvalidCredentials => 'The email or password is not correct.';

  @override
  String get errorEmailNotConfirmed =>
      'This email address has not been verified yet.';

  @override
  String get errorInvalidCode =>
      'The code is wrong or has expired. Request a new one.';

  @override
  String get errorWeakPassword =>
      'This password is too weak. Use at least 8 characters.';

  @override
  String get errorRateLimited =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get errorConflict =>
      'This was changed somewhere else. The latest version has been loaded; please check it and try again.';

  @override
  String get errorValidation =>
      'Some of the information is not valid. Please check it.';

  @override
  String get errorUnavailable =>
      'The service is not available right now. Please try again later.';

  @override
  String get errorCancelled => 'Sign-in was cancelled.';

  @override
  String get errorNotConfigured =>
      'This sign-in method is not set up in this build.';

  @override
  String get errorOther => 'Something went wrong. Please try again.';

  @override
  String errorReference(String requestId) {
    return 'Reference: $requestId';
  }

  @override
  String get welcomeTagline =>
      'Understand your carbon footprint, one everyday choice at a time.';

  @override
  String get welcomeHonesty =>
      'Numbers in CarbonLite are estimates built from what you tell us. We show how sure we are, and we never invent data.';

  @override
  String get createAccount => 'Create account';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get signInWithGoogle => 'Continue with Google';

  @override
  String get noAccount => 'No account yet? Create one';

  @override
  String get haveAccount => 'Already have an account? Sign in';

  @override
  String get email => 'Email';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get password => 'Password';

  @override
  String get passwordHelp => 'At least 8 characters';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signUpPrivacyNote =>
      'We use your data only to run the app. Research use and data sharing are optional, off by default, and can be changed any time in your profile.';

  @override
  String get ageGateTitle => 'How old are you?';

  @override
  String get ageGateBody =>
      'We ask before we store anything. Your answer decides whether you can use the app.';

  @override
  String get ageUnder13 => 'Under 13';

  @override
  String get ageBand1317 => '13–17';

  @override
  String get ageBand18Plus => '18 or older';

  @override
  String get ageBlocked =>
      'Sorry, CarbonLite is for people aged 13 and over. Nothing has been saved.';

  @override
  String get verifyTitle => 'Check your email';

  @override
  String verifyBody(String email) {
    return 'We sent a 6-digit code to $email. Enter it to confirm your address.';
  }

  @override
  String get verifyCodeLabel => '6-digit code';

  @override
  String get verifyAction => 'Confirm';

  @override
  String get verifyResend => 'Send a new code';

  @override
  String get verifyResent => 'A new code was sent.';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get enterCode => 'Enter the code from your email';

  @override
  String get setupTitle => 'About you';

  @override
  String get setupBody =>
      'A few details so dates, units and language fit you. You can change them later.';

  @override
  String get fieldLanguage => 'Language';

  @override
  String get languageTr => 'Türkçe';

  @override
  String get languageEn => 'English';

  @override
  String get fieldCountry => 'Country';

  @override
  String get fieldCountryHint => 'Choose your country';

  @override
  String get fieldCity => 'City (optional)';

  @override
  String get fieldTimezone => 'Time zone';

  @override
  String get fieldAgeBand => 'Age';

  @override
  String get under13DialogTitle => 'Under 13';

  @override
  String get under13DialogBody =>
      'CarbonLite is for people aged 13 and over. If you continue, the account you just created will be deleted.';

  @override
  String get under13DialogConfirm => 'Delete account';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get reminderWeekly => 'Weekly reminder';

  @override
  String get reminderNote =>
      'Your choice is saved. Notifications themselves arrive in a later release.';

  @override
  String get reminderDay => 'Day';

  @override
  String get reminderTime => 'Time';

  @override
  String get reminderDefault => 'Default';

  @override
  String get consentsTitle => 'Privacy and permissions';

  @override
  String get consentsIntro =>
      'Using CarbonLite never depends on these. Each one is separate, off by default, and you can withdraw it at any time.';

  @override
  String get consentResearch => 'Research study';

  @override
  String get consentResearchBody => 'Take part in the school research study.';

  @override
  String get consentSharedTraining => 'Help improve estimates';

  @override
  String get consentSharedTrainingBody =>
      'Allow de-identified data to help train models.';

  @override
  String get consentTelemetry => 'Usage statistics';

  @override
  String get consentTelemetryBody =>
      'Share anonymous app usage to find problems.';

  @override
  String get consentUnavailable => 'Not available yet.';

  @override
  String get consentAllow => 'Allow';

  @override
  String get deleteTitle => 'Delete account';

  @override
  String get deleteBody =>
      'This permanently deletes your account and everything saved with it. This cannot be undone.';

  @override
  String get deleteConfirm => 'Delete everything';

  @override
  String get surveyTitle => 'Your habits';

  @override
  String get surveyIntro =>
      'Approximate answers are fine. If you are not sure, choose “I don\'t know”.';

  @override
  String surveyProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String surveySection(String name, int index, int total) {
    return '$name · part $index of $total';
  }

  @override
  String get surveyUnknown => 'I don\'t know';

  @override
  String get surveyNone => 'None of these';

  @override
  String get surveyNext => 'Next';

  @override
  String get surveyBack => 'Back';

  @override
  String get surveySubmit => 'Submit';

  @override
  String surveyRange(String minimum, String maximum) {
    return 'Enter a number from $minimum to $maximum';
  }

  @override
  String get surveyWholeNumber => 'Enter a whole number';

  @override
  String get surveyNumberLabel => 'Your answer';

  @override
  String get surveyOutdated =>
      'The survey has been updated. Your answers that still apply were kept; please check the rest.';

  @override
  String get surveySaved => 'Your habits were saved.';

  @override
  String get surveyClose => 'Close';

  @override
  String get habitsUpdate => 'Update your habits';

  @override
  String get habitsUpdateBody => 'Review your food and transport answers';

  @override
  String get unitPerWeek => 'times a week';

  @override
  String get unitKm => 'km';

  @override
  String get unitLPer100km => 'L per 100 km';

  @override
  String get unitKwhPer100km => 'kWh per 100 km';

  @override
  String get unitPeople => 'people';

  @override
  String get unitPerYear => 'flights a year';
}
