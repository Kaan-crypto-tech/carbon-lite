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

  @override
  String get errorAlreadySaved =>
      'Your first attempt had already been saved. Check the list before you add it again.';

  @override
  String get errorDuplicateConsumption =>
      'This food is already logged for this day. A whole-day total and a meal would count it twice. Correct the existing entry instead.';

  @override
  String get errorEditWindowClosed =>
      'Entries can only be added or changed for the last seven days. You can still delete older ones.';

  @override
  String get errorNotFound => 'This entry no longer exists.';

  @override
  String get logTitle => 'Food log';

  @override
  String get logToday => 'Today';

  @override
  String get logYesterday => 'Yesterday';

  @override
  String get logPreviousDay => 'Previous day';

  @override
  String get logNextDay => 'Next day';

  @override
  String get logEmpty =>
      'Nothing is logged for this day. That means unknown, not zero.';

  @override
  String get logAdd => 'Add food';

  @override
  String get logNoFactors =>
      'Emissions cannot be calculated yet, because the emission factors are still being reviewed. Your entries are kept and will be calculated later.';

  @override
  String get foodNewTitle => 'Add food';

  @override
  String get foodEditTitle => 'Correct entry';

  @override
  String get foodField => 'Food';

  @override
  String get foodChoose => 'Choose a food';

  @override
  String get foodSearch => 'Search foods';

  @override
  String get foodNoMatch =>
      'No food matches. Choose the closest group, such as “Vegetables (mixed or unknown)”.';

  @override
  String get foodDate => 'Date';

  @override
  String get mealField => 'Meal';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get mealSnack => 'Snack';

  @override
  String get mealWholeDay => 'Whole day (total)';

  @override
  String get unitGrams => 'Grams';

  @override
  String get unitPortions => 'Portions';

  @override
  String get amountField => 'Amount';

  @override
  String amountInvalid(String maximum) {
    return 'Enter a number above 0, up to $maximum, with at most two decimals.';
  }

  @override
  String portionMass(String grams) {
    return '1 portion = $grams g';
  }

  @override
  String get gramsOnly =>
      'There is no sourced portion size for this food yet, so enter grams.';

  @override
  String get basisRaw =>
      'Weigh it raw, without bones, shells or peel you do not eat.';

  @override
  String get basisCooked => 'Use the cooked weight, without bones.';

  @override
  String get basisAsSold => 'Use the weight as you eat or buy it.';

  @override
  String get amountApproximate => 'This is an estimate';

  @override
  String get amountUnusualTitle => 'Is this amount right?';

  @override
  String amountUnusualBody(String amount) {
    return '$amount is unusually large for one entry.';
  }

  @override
  String get amountUnusualConfirm => 'Yes, save';

  @override
  String amountGrams(String amount) {
    return '$amount g';
  }

  @override
  String amountPortions(num count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount portions',
      one: '$amount portion',
    );
    return '$_temp0';
  }

  @override
  String entrySummary(String amount, String meal) {
    return '$amount · $meal';
  }

  @override
  String resultEstimate(String kg) {
    return '≈ $kg kg CO₂e (estimate)';
  }

  @override
  String get resultMissingFactor => 'Cannot be calculated yet';

  @override
  String get resultUnspecified =>
      'Cannot be calculated: the food is not specific enough';

  @override
  String get resultUnapprovedPortion =>
      'Cannot be calculated yet: the portion size is still being reviewed';

  @override
  String resultSource(String source, String geography, String year) {
    return 'Source: $source ($geography, $year)';
  }

  @override
  String get openExisting => 'Open the existing entry';

  @override
  String get deleteEntry => 'Delete entry';

  @override
  String get deleteEntryBody => 'This removes the entry and its result.';

  @override
  String get delete => 'Delete';

  @override
  String get mealChoose => 'Choose a meal';

  @override
  String get logAddTrip => 'Add trip';

  @override
  String get tripNewTitle => 'Add trip';

  @override
  String get tripEditTitle => 'Correct trip';

  @override
  String get tripMode => 'How did you travel?';

  @override
  String get tripModeChoose => 'Choose how you travelled';

  @override
  String get tripDistance => 'Distance (km)';

  @override
  String tripDistanceInvalid(String maximum) {
    return 'Enter kilometres above 0, up to $maximum, with at most two decimals.';
  }

  @override
  String get tripDistanceApproximate => 'The distance is an estimate';

  @override
  String get tripFuel => 'Fuel';

  @override
  String get tripFuelChoose => 'Choose the fuel';

  @override
  String get tripConsumptionLitres => 'Fuel use (L per 100 km)';

  @override
  String get tripConsumptionKwh => 'Energy use (kWh per 100 km)';

  @override
  String tripConsumptionInvalid(String minimum, String maximum) {
    return 'Enter a number from $minimum to $maximum.';
  }

  @override
  String get tripConsumptionUnknown => 'I don\'t know the fuel use';

  @override
  String get tripConsumptionHelp =>
      'Your car\'s trip computer shows it. Without it the trip cannot be calculated.';

  @override
  String get tripFromSurvey =>
      'Filled in from your habits survey. Change it if this trip was different.';

  @override
  String get tripOccupants => 'People in the car, including you';

  @override
  String get tripRiders => 'People on the motorcycle, including you';

  @override
  String get tripShared =>
      'The emissions are shared equally by everyone on board.';

  @override
  String get tripActive =>
      'Walking and cycling burn no fuel, so the counted result is zero. Making the bicycle or your food is not part of this number.';

  @override
  String get resultNoOperationalEmissions => 'No fuel emissions';

  @override
  String get resultUnsupportedMode =>
      'Cannot be calculated yet: there is no reliable factor for this mode in Türkiye';

  @override
  String get resultMissingConsumption =>
      'Cannot be calculated: the fuel use is not known';

  @override
  String get resultMissingChargingEfficiency =>
      'Cannot be calculated yet: charging losses still need a reliable source';

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String get homeTitle => 'Your footprint overview';

  @override
  String get homeEmpty =>
      'Nothing is logged for this day, so its footprint is unknown, not zero.';

  @override
  String get homePartial => 'Partial total';

  @override
  String get homeUncomputable => 'No total yet';

  @override
  String get homeTotal => 'Total of your entries';

  @override
  String homeMissing(int missing, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$missing of $_temp0 could not be calculated. The total leaves out whatever they caused.';
  }

  @override
  String homeReason(int count, String reason) {
    return '$count × $reason';
  }

  @override
  String homeApproximate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries use',
      one: '1 entry uses',
    );
    return '$_temp0 an amount you estimated.';
  }

  @override
  String get homeScope =>
      'Counts only the food and trips you logged. Energy, water, waste, clothing and digital use are not included yet.';

  @override
  String get homeCategories => 'By category';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get homeCategoryEmpty => 'No entries';

  @override
  String homeEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return '$_temp0';
  }

  @override
  String homeShare(String percent) {
    return '$percent% of the total';
  }

  @override
  String get homeOpenLog => 'See the entries of this day';

  @override
  String get homeSources => 'How this is estimated';

  @override
  String get homeMethod =>
      'Each entry\'s amount is multiplied by a published emission factor. The result is an estimate, not a measurement.';

  @override
  String get historyTitle => 'History';

  @override
  String get historyAll => 'All';

  @override
  String get historyEmpty => 'No entries yet.';

  @override
  String get historyEnd => 'That is everything you logged.';

  @override
  String get entryTitle => 'Entry';

  @override
  String get entryReadOnly =>
      'This entry is older than seven days, so it can no longer be changed. You can still delete it.';

  @override
  String get flightFrom => 'From';

  @override
  String get flightTo => 'To';

  @override
  String get flightChooseAirport => 'Choose an airport';

  @override
  String get flightSearch => 'City, airport or code';

  @override
  String get flightSearchHelp =>
      'Type at least two letters. For places abroad, try the English name or the three-letter code.';

  @override
  String get flightNoAirport => 'No airport matches.';

  @override
  String get flightSameAirport => 'Choose two different airports';

  @override
  String get flightCabin => 'Cabin class';

  @override
  String get flightCabinChoose => 'Choose the cabin class';

  @override
  String get flightNote =>
      'The distance is the straight line between the airports. Log each flight of a connection separately. Other climate effects of flying, such as condensation trails, are not included.';

  @override
  String get comparisonField =>
      'How would you have travelled otherwise? (optional)';

  @override
  String get comparisonNone => 'No comparison';

  @override
  String get comparisonHelp =>
      'Shows what the same distance would have caused. It never changes your footprint.';

  @override
  String get comparisonCar =>
      'Uses the car from your habits survey, with only you in it.';

  @override
  String comparisonShort(String mode, String result) {
    return '$mode instead: $result';
  }

  @override
  String get comparisonNote =>
      'Hypothetical. It is not subtracted from your footprint.';

  @override
  String get errorRoutineLimit =>
      'You have 50 favourites, which is the most that can be saved. Delete one first.';

  @override
  String get entryRepeat => 'Repeat';

  @override
  String get routineAdd => 'Add to favourites';

  @override
  String get routinesTitle => 'Favourites and routines';

  @override
  String get routinesEmpty =>
      'Nothing saved yet. Save a meal or trip that you log often, then add it with a few taps.';

  @override
  String get routinesHelp =>
      'Tap one to log it. You can still change it before saving.';

  @override
  String get routineNewFood => 'New food favourite';

  @override
  String get routineNewTrip => 'New trip favourite';

  @override
  String get routineEdit => 'Edit favourite';

  @override
  String get routineNew => 'New favourite';

  @override
  String get routineName => 'Name';

  @override
  String get routineNameInvalid => 'Enter a name of up to 60 characters.';

  @override
  String get routineContent => 'Entry';

  @override
  String get routineDays => 'Suggest on these days (optional)';

  @override
  String get routineDaysHelp =>
      'With days it becomes a routine: the Log tab suggests it, and nothing is logged until you confirm.';

  @override
  String get routineDelete => 'Delete favourite';

  @override
  String get routineDeleteBody => 'Entries you already logged with it stay.';

  @override
  String get suggestionTitle => 'Usual for this day';

  @override
  String get suggestionHelp => 'Not logged yet and not counted.';

  @override
  String get suggestionEdit => 'Edit';

  @override
  String get routinesFailed => 'Your routines could not be loaded.';

  @override
  String offlineNotice(String time) {
    return 'No connection. Last updated: $time';
  }

  @override
  String get homeNotOnPhone =>
      'There is no connection, and this day\'s total is not on the phone.';

  @override
  String get logNotOnPhone =>
      'There is no connection, so entries sent earlier for this day cannot be shown.';

  @override
  String get historyOffline => 'Older entries need a connection.';

  @override
  String get pendingTitle => 'Waiting to be sent';

  @override
  String get pendingHelp =>
      'These entries are only on this phone. They are sent while the app is open and count once the server has them.';

  @override
  String get pendingEmpty => 'Everything has been sent.';

  @override
  String get pendingSend => 'Send now';

  @override
  String pendingWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries are',
      one: '1 entry is',
    );
    return '$_temp0 waiting to be sent and not counted yet.';
  }

  @override
  String pendingRefused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries were',
      one: '1 entry was',
    );
    return '$_temp0 not accepted. Tap to check.';
  }

  @override
  String get pendingState => 'Waiting to be sent, not counted yet';

  @override
  String pendingDeadline(String date) {
    return 'Waiting to be sent. Connect by $date, or it can no longer be added.';
  }

  @override
  String get pendingNotSent => 'Not accepted.';

  @override
  String get pendingKept =>
      'Saved on this phone. It will be sent when there is a connection.';

  @override
  String pendingSignOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries have',
      one: '1 entry has',
    );
    return '$_temp0 not been sent. Signing out deletes them from this phone.';
  }
}
