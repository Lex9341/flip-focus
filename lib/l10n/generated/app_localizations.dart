import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Flip Focus'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @focus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focus;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @themes.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get themes;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Stop and save'**
  String get clear;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @allTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get allTime;

  /// No description provided for @recentSessions.
  ///
  /// In en, this message translates to:
  /// **'Recent sessions'**
  String get recentSessions;

  /// No description provided for @latestSessions.
  ///
  /// In en, this message translates to:
  /// **'Latest sessions'**
  String get latestSessions;

  /// No description provided for @partial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get partial;

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @freePlan.
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get freePlan;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get free;

  /// No description provided for @vip.
  ///
  /// In en, this message translates to:
  /// **'VIP'**
  String get vip;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @keepScreenAwake.
  ///
  /// In en, this message translates to:
  /// **'Keep screen awake'**
  String get keepScreenAwake;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @russian.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get russian;

  /// No description provided for @timer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timer;

  /// No description provided for @breakLabel.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get breakLabel;

  /// No description provided for @cycles.
  ///
  /// In en, this message translates to:
  /// **'Cycles'**
  String get cycles;

  /// No description provided for @chooseTimeDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose a time and give it your full attention.'**
  String get chooseTimeDescription;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @customTime.
  ///
  /// In en, this message translates to:
  /// **'Custom time'**
  String get customTime;

  /// No description provided for @minutesInput.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutesInput;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @set.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get set;

  /// No description provided for @completedTimeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your completed time will appear here.'**
  String get completedTimeEmpty;

  /// No description provided for @focusDescription.
  ///
  /// In en, this message translates to:
  /// **'Focused time followed by a quiet break.'**
  String get focusDescription;

  /// No description provided for @sessionPlan.
  ///
  /// In en, this message translates to:
  /// **'Session plan'**
  String get sessionPlan;

  /// No description provided for @cycleProgress.
  ///
  /// In en, this message translates to:
  /// **'Cycle {current} of {total}'**
  String cycleProgress(int current, int total);

  /// No description provided for @sessionComplete.
  ///
  /// In en, this message translates to:
  /// **'Session complete'**
  String get sessionComplete;

  /// No description provided for @focusComplete.
  ///
  /// In en, this message translates to:
  /// **'Focus complete'**
  String get focusComplete;

  /// No description provided for @statsDescription.
  ///
  /// In en, this message translates to:
  /// **'Time as it happened. Nothing more, nothing less.'**
  String get statsDescription;

  /// No description provided for @bestDay.
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get bestDay;

  /// No description provided for @bestDayWithDate.
  ///
  /// In en, this message translates to:
  /// **'Best day · {date}'**
  String bestDayWithDate(String date);

  /// No description provided for @averagePerActiveDay.
  ///
  /// In en, this message translates to:
  /// **'Average per active day'**
  String get averagePerActiveDay;

  /// No description provided for @sessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessions;

  /// No description provided for @partialSessions.
  ///
  /// In en, this message translates to:
  /// **'Partial sessions'**
  String get partialSessions;

  /// No description provided for @noSessionsYet.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet.'**
  String get noSessionsYet;

  /// No description provided for @flipFocusUser.
  ///
  /// In en, this message translates to:
  /// **'Flip Focus user'**
  String get flipFocusUser;

  /// No description provided for @personalize.
  ///
  /// In en, this message translates to:
  /// **'Personalize'**
  String get personalize;

  /// No description provided for @darkGrey.
  ///
  /// In en, this message translates to:
  /// **'Dark Grey'**
  String get darkGrey;

  /// No description provided for @softLight.
  ///
  /// In en, this message translates to:
  /// **'Soft Light'**
  String get softLight;

  /// No description provided for @cleanGrey.
  ///
  /// In en, this message translates to:
  /// **'Clean Grey'**
  String get cleanGrey;

  /// No description provided for @amberGold.
  ///
  /// In en, this message translates to:
  /// **'Amber Gold'**
  String get amberGold;

  /// No description provided for @vipThemeCollection.
  ///
  /// In en, this message translates to:
  /// **'VIP theme collection'**
  String get vipThemeCollection;

  /// No description provided for @upgradeToVip.
  ///
  /// In en, this message translates to:
  /// **'Unlock VIP'**
  String get upgradeToVip;

  /// No description provided for @vipUnlocked.
  ///
  /// In en, this message translates to:
  /// **'VIP unlocked'**
  String get vipUnlocked;

  /// No description provided for @vipDescriptionReal.
  ///
  /// In en, this message translates to:
  /// **'Unlock the Amber Gold theme with a one-time purchase.'**
  String get vipDescriptionReal;

  /// No description provided for @vipUnlockedDescription.
  ///
  /// In en, this message translates to:
  /// **'The Amber Gold theme is available in Personalize → Themes.'**
  String get vipUnlockedDescription;

  /// No description provided for @signInToUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account first to purchase VIP.'**
  String get signInToUpgrade;

  /// No description provided for @purchasePending.
  ///
  /// In en, this message translates to:
  /// **'Finishing purchase...'**
  String get purchasePending;

  /// No description provided for @localDataOnly.
  ///
  /// In en, this message translates to:
  /// **'Local data only'**
  String get localDataOnly;

  /// No description provided for @privacyIntro.
  ///
  /// In en, this message translates to:
  /// **'This policy describes how Flip Focus handles data in the current beta.'**
  String get privacyIntro;

  /// No description provided for @privacyAccountsOptional.
  ///
  /// In en, this message translates to:
  /// **'Creating an account is optional. Flip Focus works fully offline without one.'**
  String get privacyAccountsOptional;

  /// No description provided for @privacyLocalStorage.
  ///
  /// In en, this message translates to:
  /// **'Timer sessions, focus sessions, statistics, theme, language, and settings always stay on the user\'s device first, whether or not an account exists.'**
  String get privacyLocalStorage;

  /// No description provided for @privacyDataStoredOnServer.
  ///
  /// In en, this message translates to:
  /// **'If you create an account, the server stores your email address, a hashed password (never the plain-text password), and your timer/focus session history.'**
  String get privacyDataStoredOnServer;

  /// No description provided for @privacyBackendSync.
  ///
  /// In en, this message translates to:
  /// **'Signed-in sessions sync to our server so your history is available if you sign in on another device. This only happens after you explicitly create an account or sign in.'**
  String get privacyBackendSync;

  /// No description provided for @privacyAccountDeletion.
  ///
  /// In en, this message translates to:
  /// **'You can permanently delete your account and all of its server-side data at any time from Account -> Delete account.'**
  String get privacyAccountDeletion;

  /// No description provided for @privacyNoPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments, subscriptions, and VIP purchases are not available in this beta.'**
  String get privacyNoPayments;

  /// No description provided for @privacyNoAnalytics.
  ///
  /// In en, this message translates to:
  /// **'The app does not include analytics or crash reporting.'**
  String get privacyNoAnalytics;

  /// No description provided for @privacyLocalDeviceApis.
  ///
  /// In en, this message translates to:
  /// **'Sound, vibration, and keep-screen-awake use local device APIs where supported.'**
  String get privacyLocalDeviceApis;

  /// No description provided for @privacyFutureFeatures.
  ///
  /// In en, this message translates to:
  /// **'If payments, analytics, or crash reporting are added later, this policy must be updated first.'**
  String get privacyFutureFeatures;

  /// No description provided for @privacyNoSale.
  ///
  /// In en, this message translates to:
  /// **'The app does not sell personal data.'**
  String get privacyNoSale;

  /// No description provided for @privacyFutureUpdate.
  ///
  /// In en, this message translates to:
  /// **'You can delete local data on this device by clearing app data or uninstalling the app; this is separate from deleting your account on the server.'**
  String get privacyFutureUpdate;

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 min} =1{1 min} other{{count} min}}'**
  String durationMinutes(int count);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 h} other{{count} h}}'**
  String durationHours(int count);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @minutesValue.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesValue(int count);

  /// No description provided for @customTimeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number between 1 and 1440.'**
  String get customTimeInvalid;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all'**
  String get deleteAll;

  /// No description provided for @deleteSessionConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this session?'**
  String get deleteSessionConfirmTitle;

  /// No description provided for @deleteSessionConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes the session from your local history. This can\'t be undone.'**
  String get deleteSessionConfirmMessage;

  /// No description provided for @deleteAllConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all sessions?'**
  String get deleteAllConfirmTitle;

  /// No description provided for @deleteAllConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This removes all local timer and focus history. This can\'t be undone.'**
  String get deleteAllConfirmMessage;

  /// No description provided for @sessionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Session deleted'**
  String get sessionDeleted;

  /// No description provided for @allSessionsDeleted.
  ///
  /// In en, this message translates to:
  /// **'All sessions deleted'**
  String get allSessionsDeleted;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet. Finished and stopped sessions appear here.'**
  String get historyEmpty;

  /// No description provided for @resumeSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue your session?'**
  String get resumeSessionTitle;

  /// No description provided for @resumeSessionMessage.
  ///
  /// In en, this message translates to:
  /// **'Flip Focus found an unfinished session that didn\'t get saved last time.'**
  String get resumeSessionMessage;

  /// No description provided for @resumeAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get resumeAction;

  /// No description provided for @discardAction.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardAction;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get alreadyHaveAccount;

  /// No description provided for @needAccount.
  ///
  /// In en, this message translates to:
  /// **'Need an account? Create one'**
  String get needAccount;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String signedInAs(String email);

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @accountSyncNote.
  ///
  /// In en, this message translates to:
  /// **'Sessions saved from now on will sync to your account across devices.'**
  String get accountSyncNote;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and all sessions stored on the server. Local history on this device is not affected unless you also clear it from History. Enter your password to confirm.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted.'**
  String get accountDeleted;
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
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
