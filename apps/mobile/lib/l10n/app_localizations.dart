import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'CarbonLite'**
  String get appName;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabLog.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get tabLog;

  /// No description provided for @tabAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get tabAnalytics;

  /// No description provided for @tabRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get tabRecommendations;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @placeholderAnalyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get placeholderAnalyticsTitle;

  /// No description provided for @placeholderAnalyticsBody.
  ///
  /// In en, this message translates to:
  /// **'Charts need your logged activity. Until then there is nothing to show, and we do not show made-up numbers.'**
  String get placeholderAnalyticsBody;

  /// No description provided for @placeholderRecommendationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get placeholderRecommendationsTitle;

  /// No description provided for @placeholderRecommendationsBody.
  ///
  /// In en, this message translates to:
  /// **'Suggestions are based on your own history, so they start after you have logged some activity.'**
  String get placeholderRecommendationsBody;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get errorUnauthenticated;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email or password is not correct.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'This email address has not been verified yet.'**
  String get errorEmailNotConfirmed;

  /// No description provided for @errorInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or has expired. Request a new one.'**
  String get errorInvalidCode;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'This password is too weak. Use at least 8 characters.'**
  String get errorWeakPassword;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get errorRateLimited;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'This was changed somewhere else. The latest version has been loaded; please check it and try again.'**
  String get errorConflict;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Some of the information is not valid. Please check it.'**
  String get errorValidation;

  /// No description provided for @errorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The service is not available right now. Please try again later.'**
  String get errorUnavailable;

  /// No description provided for @errorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled.'**
  String get errorCancelled;

  /// No description provided for @errorNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is not set up in this build.'**
  String get errorNotConfigured;

  /// No description provided for @errorOther.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorOther;

  /// No description provided for @errorReference.
  ///
  /// In en, this message translates to:
  /// **'Reference: {requestId}'**
  String errorReference(String requestId);

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Understand your carbon footprint, one everyday choice at a time.'**
  String get welcomeTagline;

  /// No description provided for @welcomeHonesty.
  ///
  /// In en, this message translates to:
  /// **'Numbers in CarbonLite are estimates built from what you tell us. We show how sure we are, and we never invent data.'**
  String get welcomeHonesty;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInWithGoogle;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Create one'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccount;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHelp.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHelp;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequired;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signUpPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'We use your data only to run the app. Research use and data sharing are optional, off by default, and can be changed any time in your profile.'**
  String get signUpPrivacyNote;

  /// No description provided for @ageGateTitle.
  ///
  /// In en, this message translates to:
  /// **'How old are you?'**
  String get ageGateTitle;

  /// No description provided for @ageGateBody.
  ///
  /// In en, this message translates to:
  /// **'We ask before we store anything. Your answer decides whether you can use the app.'**
  String get ageGateBody;

  /// No description provided for @ageUnder13.
  ///
  /// In en, this message translates to:
  /// **'Under 13'**
  String get ageUnder13;

  /// No description provided for @ageBand1317.
  ///
  /// In en, this message translates to:
  /// **'13–17'**
  String get ageBand1317;

  /// No description provided for @ageBand18Plus.
  ///
  /// In en, this message translates to:
  /// **'18 or older'**
  String get ageBand18Plus;

  /// No description provided for @ageBlocked.
  ///
  /// In en, this message translates to:
  /// **'Sorry, CarbonLite is for people aged 13 and over. Nothing has been saved.'**
  String get ageBlocked;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get verifyTitle;

  /// No description provided for @verifyBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}. Enter it to confirm your address.'**
  String verifyBody(String email);

  /// No description provided for @verifyCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get verifyCodeLabel;

  /// No description provided for @verifyAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get verifyAction;

  /// No description provided for @verifyResend.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get verifyResend;

  /// No description provided for @verifyResent.
  ///
  /// In en, this message translates to:
  /// **'A new code was sent.'**
  String get verifyResent;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the code from your email'**
  String get enterCode;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get setupTitle;

  /// No description provided for @setupBody.
  ///
  /// In en, this message translates to:
  /// **'A few details so dates, units and language fit you. You can change them later.'**
  String get setupBody;

  /// No description provided for @fieldLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get fieldLanguage;

  /// No description provided for @languageTr.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get languageTr;

  /// No description provided for @languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @fieldCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get fieldCountry;

  /// No description provided for @fieldCountryHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your country'**
  String get fieldCountryHint;

  /// No description provided for @fieldCity.
  ///
  /// In en, this message translates to:
  /// **'City (optional)'**
  String get fieldCity;

  /// No description provided for @fieldTimezone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get fieldTimezone;

  /// No description provided for @fieldAgeBand.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get fieldAgeBand;

  /// No description provided for @under13DialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Under 13'**
  String get under13DialogTitle;

  /// No description provided for @under13DialogBody.
  ///
  /// In en, this message translates to:
  /// **'CarbonLite is for people aged 13 and over. If you continue, the account you just created will be deleted.'**
  String get under13DialogBody;

  /// No description provided for @under13DialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get under13DialogConfirm;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// No description provided for @reminderWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly reminder'**
  String get reminderWeekly;

  /// No description provided for @reminderNote.
  ///
  /// In en, this message translates to:
  /// **'Your choice is saved. Notifications themselves arrive in a later release.'**
  String get reminderNote;

  /// No description provided for @reminderDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get reminderDay;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get reminderTime;

  /// No description provided for @reminderDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get reminderDefault;

  /// No description provided for @consentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy and permissions'**
  String get consentsTitle;

  /// No description provided for @consentsIntro.
  ///
  /// In en, this message translates to:
  /// **'Using CarbonLite never depends on these. Each one is separate, off by default, and you can withdraw it at any time.'**
  String get consentsIntro;

  /// No description provided for @consentResearch.
  ///
  /// In en, this message translates to:
  /// **'Research study'**
  String get consentResearch;

  /// No description provided for @consentResearchBody.
  ///
  /// In en, this message translates to:
  /// **'Take part in the school research study.'**
  String get consentResearchBody;

  /// No description provided for @consentSharedTraining.
  ///
  /// In en, this message translates to:
  /// **'Help improve estimates'**
  String get consentSharedTraining;

  /// No description provided for @consentSharedTrainingBody.
  ///
  /// In en, this message translates to:
  /// **'Allow de-identified data to help train models.'**
  String get consentSharedTrainingBody;

  /// No description provided for @consentTelemetry.
  ///
  /// In en, this message translates to:
  /// **'Usage statistics'**
  String get consentTelemetry;

  /// No description provided for @consentTelemetryBody.
  ///
  /// In en, this message translates to:
  /// **'Share anonymous app usage to find problems.'**
  String get consentTelemetryBody;

  /// No description provided for @consentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available yet.'**
  String get consentUnavailable;

  /// No description provided for @consentAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get consentAllow;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and everything saved with it. This cannot be undone.'**
  String get deleteBody;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteConfirm;

  /// No description provided for @surveyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your habits'**
  String get surveyTitle;

  /// No description provided for @surveyIntro.
  ///
  /// In en, this message translates to:
  /// **'Approximate answers are fine. If you are not sure, choose “I don\'t know”.'**
  String get surveyIntro;

  /// No description provided for @surveyProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String surveyProgress(int current, int total);

  /// No description provided for @surveySection.
  ///
  /// In en, this message translates to:
  /// **'{name} · part {index} of {total}'**
  String surveySection(String name, int index, int total);

  /// No description provided for @surveyUnknown.
  ///
  /// In en, this message translates to:
  /// **'I don\'t know'**
  String get surveyUnknown;

  /// No description provided for @surveyNone.
  ///
  /// In en, this message translates to:
  /// **'None of these'**
  String get surveyNone;

  /// No description provided for @surveyNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get surveyNext;

  /// No description provided for @surveyBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get surveyBack;

  /// No description provided for @surveySubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get surveySubmit;

  /// No description provided for @surveyRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {minimum} to {maximum}'**
  String surveyRange(String minimum, String maximum);

  /// No description provided for @surveyWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get surveyWholeNumber;

  /// No description provided for @surveyNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get surveyNumberLabel;

  /// No description provided for @surveyOutdated.
  ///
  /// In en, this message translates to:
  /// **'The survey has been updated. Your answers that still apply were kept; please check the rest.'**
  String get surveyOutdated;

  /// No description provided for @surveySaved.
  ///
  /// In en, this message translates to:
  /// **'Your habits were saved.'**
  String get surveySaved;

  /// No description provided for @surveyClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get surveyClose;

  /// No description provided for @habitsUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update your habits'**
  String get habitsUpdate;

  /// No description provided for @habitsUpdateBody.
  ///
  /// In en, this message translates to:
  /// **'Review your food and transport answers'**
  String get habitsUpdateBody;

  /// No description provided for @unitPerWeek.
  ///
  /// In en, this message translates to:
  /// **'times a week'**
  String get unitPerWeek;

  /// No description provided for @unitKm.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get unitKm;

  /// No description provided for @unitLPer100km.
  ///
  /// In en, this message translates to:
  /// **'L per 100 km'**
  String get unitLPer100km;

  /// No description provided for @unitKwhPer100km.
  ///
  /// In en, this message translates to:
  /// **'kWh per 100 km'**
  String get unitKwhPer100km;

  /// No description provided for @unitPeople.
  ///
  /// In en, this message translates to:
  /// **'people'**
  String get unitPeople;

  /// No description provided for @unitPerYear.
  ///
  /// In en, this message translates to:
  /// **'flights a year'**
  String get unitPerYear;

  /// No description provided for @errorAlreadySaved.
  ///
  /// In en, this message translates to:
  /// **'Your first attempt had already been saved. Check the list before you add it again.'**
  String get errorAlreadySaved;

  /// No description provided for @errorDuplicateConsumption.
  ///
  /// In en, this message translates to:
  /// **'This food is already logged for this day. A whole-day total and a meal would count it twice. Correct the existing entry instead.'**
  String get errorDuplicateConsumption;

  /// No description provided for @errorEditWindowClosed.
  ///
  /// In en, this message translates to:
  /// **'Entries can only be added or changed for the last seven days. You can still delete older ones.'**
  String get errorEditWindowClosed;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This entry no longer exists.'**
  String get errorNotFound;

  /// No description provided for @logTitle.
  ///
  /// In en, this message translates to:
  /// **'Food log'**
  String get logTitle;

  /// No description provided for @logToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get logToday;

  /// No description provided for @logYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get logYesterday;

  /// No description provided for @logPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get logPreviousDay;

  /// No description provided for @logNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get logNextDay;

  /// No description provided for @logEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is logged for this day. That means unknown, not zero.'**
  String get logEmpty;

  /// No description provided for @logAdd.
  ///
  /// In en, this message translates to:
  /// **'Add food'**
  String get logAdd;

  /// No description provided for @logNoFactors.
  ///
  /// In en, this message translates to:
  /// **'Emissions cannot be calculated yet, because the emission factors are still being reviewed. Your entries are kept and will be calculated later.'**
  String get logNoFactors;

  /// No description provided for @foodNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Add food'**
  String get foodNewTitle;

  /// No description provided for @foodEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct entry'**
  String get foodEditTitle;

  /// No description provided for @foodField.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get foodField;

  /// No description provided for @foodChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a food'**
  String get foodChoose;

  /// No description provided for @foodSearch.
  ///
  /// In en, this message translates to:
  /// **'Search foods'**
  String get foodSearch;

  /// No description provided for @foodNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No food matches. Choose the closest group, such as “Vegetables (mixed or unknown)”.'**
  String get foodNoMatch;

  /// No description provided for @foodDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get foodDate;

  /// No description provided for @mealField.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get mealField;

  /// No description provided for @mealBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealDinner;

  /// No description provided for @mealSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get mealSnack;

  /// No description provided for @mealWholeDay.
  ///
  /// In en, this message translates to:
  /// **'Whole day (total)'**
  String get mealWholeDay;

  /// No description provided for @unitGrams.
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get unitGrams;

  /// No description provided for @unitPortions.
  ///
  /// In en, this message translates to:
  /// **'Portions'**
  String get unitPortions;

  /// No description provided for @amountField.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountField;

  /// No description provided for @amountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number above 0, up to {maximum}, with at most two decimals.'**
  String amountInvalid(String maximum);

  /// No description provided for @portionMass.
  ///
  /// In en, this message translates to:
  /// **'1 portion = {grams} g'**
  String portionMass(String grams);

  /// No description provided for @gramsOnly.
  ///
  /// In en, this message translates to:
  /// **'There is no sourced portion size for this food yet, so enter grams.'**
  String get gramsOnly;

  /// No description provided for @basisRaw.
  ///
  /// In en, this message translates to:
  /// **'Weigh it raw, without bones, shells or peel you do not eat.'**
  String get basisRaw;

  /// No description provided for @basisCooked.
  ///
  /// In en, this message translates to:
  /// **'Use the cooked weight, without bones.'**
  String get basisCooked;

  /// No description provided for @basisAsSold.
  ///
  /// In en, this message translates to:
  /// **'Use the weight as you eat or buy it.'**
  String get basisAsSold;

  /// No description provided for @amountApproximate.
  ///
  /// In en, this message translates to:
  /// **'This is an estimate'**
  String get amountApproximate;

  /// No description provided for @amountUnusualTitle.
  ///
  /// In en, this message translates to:
  /// **'Is this amount right?'**
  String get amountUnusualTitle;

  /// No description provided for @amountUnusualBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} is unusually large for one entry.'**
  String amountUnusualBody(String amount);

  /// No description provided for @amountUnusualConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, save'**
  String get amountUnusualConfirm;

  /// No description provided for @amountGrams.
  ///
  /// In en, this message translates to:
  /// **'{amount} g'**
  String amountGrams(String amount);

  /// No description provided for @amountPortions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{amount} portion} other{{amount} portions}}'**
  String amountPortions(num count, String amount);

  /// No description provided for @entrySummary.
  ///
  /// In en, this message translates to:
  /// **'{amount} · {meal}'**
  String entrySummary(String amount, String meal);

  /// No description provided for @resultEstimate.
  ///
  /// In en, this message translates to:
  /// **'≈ {kg} kg CO₂e (estimate)'**
  String resultEstimate(String kg);

  /// No description provided for @resultMissingFactor.
  ///
  /// In en, this message translates to:
  /// **'Cannot be calculated yet'**
  String get resultMissingFactor;

  /// No description provided for @resultUnspecified.
  ///
  /// In en, this message translates to:
  /// **'Cannot be calculated: the food is not specific enough'**
  String get resultUnspecified;

  /// No description provided for @resultUnapprovedPortion.
  ///
  /// In en, this message translates to:
  /// **'Cannot be calculated yet: the portion size is still being reviewed'**
  String get resultUnapprovedPortion;

  /// No description provided for @resultSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source} ({geography}, {year})'**
  String resultSource(String source, String geography, String year);

  /// No description provided for @openExisting.
  ///
  /// In en, this message translates to:
  /// **'Open the existing entry'**
  String get openExisting;

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get deleteEntry;

  /// No description provided for @deleteEntryBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the entry and its result.'**
  String get deleteEntryBody;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @mealChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a meal'**
  String get mealChoose;

  /// No description provided for @logAddTrip.
  ///
  /// In en, this message translates to:
  /// **'Add trip'**
  String get logAddTrip;

  /// No description provided for @tripNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Add trip'**
  String get tripNewTitle;

  /// No description provided for @tripEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct trip'**
  String get tripEditTitle;

  /// No description provided for @tripMode.
  ///
  /// In en, this message translates to:
  /// **'How did you travel?'**
  String get tripMode;

  /// No description provided for @tripModeChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose how you travelled'**
  String get tripModeChoose;

  /// No description provided for @tripDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance (km)'**
  String get tripDistance;

  /// No description provided for @tripDistanceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter kilometres above 0, up to {maximum}, with at most two decimals.'**
  String tripDistanceInvalid(String maximum);

  /// No description provided for @tripDistanceApproximate.
  ///
  /// In en, this message translates to:
  /// **'The distance is an estimate'**
  String get tripDistanceApproximate;

  /// No description provided for @tripFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get tripFuel;

  /// No description provided for @tripFuelChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose the fuel'**
  String get tripFuelChoose;

  /// No description provided for @tripConsumptionLitres.
  ///
  /// In en, this message translates to:
  /// **'Fuel use (L per 100 km)'**
  String get tripConsumptionLitres;

  /// No description provided for @tripConsumptionKwh.
  ///
  /// In en, this message translates to:
  /// **'Energy use (kWh per 100 km)'**
  String get tripConsumptionKwh;

  /// No description provided for @tripConsumptionInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {minimum} to {maximum}.'**
  String tripConsumptionInvalid(String minimum, String maximum);

  /// No description provided for @tripConsumptionUnknown.
  ///
  /// In en, this message translates to:
  /// **'I don\'t know the fuel use'**
  String get tripConsumptionUnknown;

  /// No description provided for @tripConsumptionHelp.
  ///
  /// In en, this message translates to:
  /// **'Your car\'s trip computer shows it. Without it the trip cannot be calculated.'**
  String get tripConsumptionHelp;

  /// No description provided for @tripFromSurvey.
  ///
  /// In en, this message translates to:
  /// **'Filled in from your habits survey. Change it if this trip was different.'**
  String get tripFromSurvey;

  /// No description provided for @tripOccupants.
  ///
  /// In en, this message translates to:
  /// **'People in the car, including you'**
  String get tripOccupants;

  /// No description provided for @tripRiders.
  ///
  /// In en, this message translates to:
  /// **'People on the motorcycle, including you'**
  String get tripRiders;

  /// No description provided for @tripShared.
  ///
  /// In en, this message translates to:
  /// **'The emissions are shared equally by everyone on board.'**
  String get tripShared;

  /// No description provided for @tripActive.
  ///
  /// In en, this message translates to:
  /// **'Walking and cycling burn no fuel, so the counted result is zero. Making the bicycle or your food is not part of this number.'**
  String get tripActive;

  /// No description provided for @resultNoOperationalEmissions.
  ///
  /// In en, this message translates to:
  /// **'No fuel emissions'**
  String get resultNoOperationalEmissions;

  /// No description provided for @resultUnsupportedMode.
  ///
  /// In en, this message translates to:
  /// **'Cannot be calculated yet: there is no reliable factor for this mode in Türkiye'**
  String get resultUnsupportedMode;

  /// No description provided for @resultMissingConsumption.
  ///
  /// In en, this message translates to:
  /// **'Cannot be calculated: the fuel use is not known'**
  String get resultMissingConsumption;

  /// No description provided for @resultMissingChargingEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Cannot be calculated yet: charging losses still need a reliable source'**
  String get resultMissingChargingEfficiency;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKm(String km);

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your footprint overview'**
  String get homeTitle;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is logged for this day, so its footprint is unknown, not zero.'**
  String get homeEmpty;

  /// No description provided for @homePartial.
  ///
  /// In en, this message translates to:
  /// **'Partial total'**
  String get homePartial;

  /// No description provided for @homeUncomputable.
  ///
  /// In en, this message translates to:
  /// **'No total yet'**
  String get homeUncomputable;

  /// No description provided for @homeTotal.
  ///
  /// In en, this message translates to:
  /// **'Total of your entries'**
  String get homeTotal;

  /// No description provided for @homeMissing.
  ///
  /// In en, this message translates to:
  /// **'{missing} of {count, plural, one{1 entry} other{{count} entries}} could not be calculated. The total leaves out whatever they caused.'**
  String homeMissing(int missing, int count);

  /// No description provided for @homeReason.
  ///
  /// In en, this message translates to:
  /// **'{count} × {reason}'**
  String homeReason(int count, String reason);

  /// No description provided for @homeApproximate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 entry uses} other{{count} entries use}} an amount you estimated.'**
  String homeApproximate(int count);

  /// No description provided for @homeScope.
  ///
  /// In en, this message translates to:
  /// **'Counts only the food and trips you logged. Energy, water, waste, clothing and digital use are not included yet.'**
  String get homeScope;

  /// No description provided for @homeCategories.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get homeCategories;

  /// No description provided for @categoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoryFood;

  /// No description provided for @categoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get categoryTransport;

  /// No description provided for @homeCategoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries'**
  String get homeCategoryEmpty;

  /// No description provided for @homeEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 entry} other{{count} entries}}'**
  String homeEntries(int count);

  /// No description provided for @homeShare.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the total'**
  String homeShare(String percent);

  /// No description provided for @homeOpenLog.
  ///
  /// In en, this message translates to:
  /// **'See the entries of this day'**
  String get homeOpenLog;

  /// No description provided for @homeSources.
  ///
  /// In en, this message translates to:
  /// **'How this is estimated'**
  String get homeSources;

  /// No description provided for @homeMethod.
  ///
  /// In en, this message translates to:
  /// **'Each entry\'s amount is multiplied by a published emission factor. The result is an estimate, not a measurement.'**
  String get homeMethod;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyAll;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries yet.'**
  String get historyEmpty;

  /// No description provided for @historyEnd.
  ///
  /// In en, this message translates to:
  /// **'That is everything you logged.'**
  String get historyEnd;

  /// No description provided for @entryTitle.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get entryTitle;

  /// No description provided for @entryReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This entry is older than seven days, so it can no longer be changed. You can still delete it.'**
  String get entryReadOnly;

  /// No description provided for @flightFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get flightFrom;

  /// No description provided for @flightTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get flightTo;

  /// No description provided for @flightChooseAirport.
  ///
  /// In en, this message translates to:
  /// **'Choose an airport'**
  String get flightChooseAirport;

  /// No description provided for @flightSearch.
  ///
  /// In en, this message translates to:
  /// **'City, airport or code'**
  String get flightSearch;

  /// No description provided for @flightSearchHelp.
  ///
  /// In en, this message translates to:
  /// **'Type at least two letters. For places abroad, try the English name or the three-letter code.'**
  String get flightSearchHelp;

  /// No description provided for @flightNoAirport.
  ///
  /// In en, this message translates to:
  /// **'No airport matches.'**
  String get flightNoAirport;

  /// No description provided for @flightSameAirport.
  ///
  /// In en, this message translates to:
  /// **'Choose two different airports'**
  String get flightSameAirport;

  /// No description provided for @flightCabin.
  ///
  /// In en, this message translates to:
  /// **'Cabin class'**
  String get flightCabin;

  /// No description provided for @flightCabinChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose the cabin class'**
  String get flightCabinChoose;

  /// No description provided for @flightNote.
  ///
  /// In en, this message translates to:
  /// **'The distance is the straight line between the airports. Log each flight of a connection separately. Other climate effects of flying, such as condensation trails, are not included.'**
  String get flightNote;

  /// No description provided for @comparisonField.
  ///
  /// In en, this message translates to:
  /// **'How would you have travelled otherwise? (optional)'**
  String get comparisonField;

  /// No description provided for @comparisonNone.
  ///
  /// In en, this message translates to:
  /// **'No comparison'**
  String get comparisonNone;

  /// No description provided for @comparisonHelp.
  ///
  /// In en, this message translates to:
  /// **'Shows what the same distance would have caused. It never changes your footprint.'**
  String get comparisonHelp;

  /// No description provided for @comparisonCar.
  ///
  /// In en, this message translates to:
  /// **'Uses the car from your habits survey, with only you in it.'**
  String get comparisonCar;

  /// No description provided for @comparisonShort.
  ///
  /// In en, this message translates to:
  /// **'{mode} instead: {result}'**
  String comparisonShort(String mode, String result);

  /// No description provided for @comparisonNote.
  ///
  /// In en, this message translates to:
  /// **'Hypothetical. It is not subtracted from your footprint.'**
  String get comparisonNote;

  /// No description provided for @errorRoutineLimit.
  ///
  /// In en, this message translates to:
  /// **'You have 50 favourites, which is the most that can be saved. Delete one first.'**
  String get errorRoutineLimit;

  /// No description provided for @entryRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get entryRepeat;

  /// No description provided for @routineAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get routineAdd;

  /// No description provided for @routinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favourites and routines'**
  String get routinesTitle;

  /// No description provided for @routinesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet. Save a meal or trip that you log often, then add it with a few taps.'**
  String get routinesEmpty;

  /// No description provided for @routinesHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap one to log it. You can still change it before saving.'**
  String get routinesHelp;

  /// No description provided for @routineNewFood.
  ///
  /// In en, this message translates to:
  /// **'New food favourite'**
  String get routineNewFood;

  /// No description provided for @routineNewTrip.
  ///
  /// In en, this message translates to:
  /// **'New trip favourite'**
  String get routineNewTrip;

  /// No description provided for @routineEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit favourite'**
  String get routineEdit;

  /// No description provided for @routineNew.
  ///
  /// In en, this message translates to:
  /// **'New favourite'**
  String get routineNew;

  /// No description provided for @routineName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get routineName;

  /// No description provided for @routineNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a name of up to 60 characters.'**
  String get routineNameInvalid;

  /// No description provided for @routineContent.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get routineContent;

  /// No description provided for @routineDays.
  ///
  /// In en, this message translates to:
  /// **'Suggest on these days (optional)'**
  String get routineDays;

  /// No description provided for @routineDaysHelp.
  ///
  /// In en, this message translates to:
  /// **'With days it becomes a routine: the Log tab suggests it, and nothing is logged until you confirm.'**
  String get routineDaysHelp;

  /// No description provided for @routineDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete favourite'**
  String get routineDelete;

  /// No description provided for @routineDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Entries you already logged with it stay.'**
  String get routineDeleteBody;

  /// No description provided for @suggestionTitle.
  ///
  /// In en, this message translates to:
  /// **'Usual for this day'**
  String get suggestionTitle;

  /// No description provided for @suggestionHelp.
  ///
  /// In en, this message translates to:
  /// **'Not logged yet and not counted.'**
  String get suggestionHelp;

  /// No description provided for @suggestionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get suggestionEdit;

  /// No description provided for @routinesFailed.
  ///
  /// In en, this message translates to:
  /// **'Your routines could not be loaded.'**
  String get routinesFailed;

  /// No description provided for @offlineNotice.
  ///
  /// In en, this message translates to:
  /// **'No connection. Last updated: {time}'**
  String offlineNotice(String time);

  /// No description provided for @homeNotOnPhone.
  ///
  /// In en, this message translates to:
  /// **'There is no connection, and this day\'s total is not on the phone.'**
  String get homeNotOnPhone;

  /// No description provided for @logNotOnPhone.
  ///
  /// In en, this message translates to:
  /// **'There is no connection, so entries sent earlier for this day cannot be shown.'**
  String get logNotOnPhone;

  /// No description provided for @historyOffline.
  ///
  /// In en, this message translates to:
  /// **'Older entries need a connection.'**
  String get historyOffline;

  /// No description provided for @pendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be sent'**
  String get pendingTitle;

  /// No description provided for @pendingHelp.
  ///
  /// In en, this message translates to:
  /// **'These entries are only on this phone. They are sent while the app is open and count once the server has them.'**
  String get pendingHelp;

  /// No description provided for @pendingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Everything has been sent.'**
  String get pendingEmpty;

  /// No description provided for @pendingSend.
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get pendingSend;

  /// No description provided for @pendingWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 entry is} other{{count} entries are}} waiting to be sent and not counted yet.'**
  String pendingWaiting(int count);

  /// No description provided for @pendingRefused.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 entry was} other{{count} entries were}} not accepted. Tap to check.'**
  String pendingRefused(int count);

  /// No description provided for @pendingState.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be sent, not counted yet'**
  String get pendingState;

  /// No description provided for @pendingDeadline.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be sent. Connect by {date}, or it can no longer be added.'**
  String pendingDeadline(String date);

  /// No description provided for @pendingNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not accepted.'**
  String get pendingNotSent;

  /// No description provided for @pendingKept.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. It will be sent when there is a connection.'**
  String get pendingKept;

  /// No description provided for @pendingSignOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 entry has} other{{count} entries have}} not been sent. Signing out deletes them from this phone.'**
  String pendingSignOut(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
