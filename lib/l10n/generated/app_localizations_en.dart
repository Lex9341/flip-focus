// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Flip Focus';

  @override
  String get home => 'Home';

  @override
  String get focus => 'Focus';

  @override
  String get stats => 'Stats';

  @override
  String get account => 'Account';

  @override
  String get themes => 'Themes';

  @override
  String get settings => 'Settings';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get clear => 'Stop and save';

  @override
  String get done => 'Done';

  @override
  String get today => 'Today';

  @override
  String get week => 'Last 7 days';

  @override
  String get month => 'Month';

  @override
  String get allTime => 'All time';

  @override
  String get recentSessions => 'Recent sessions';

  @override
  String get latestSessions => 'Latest sessions';

  @override
  String get partial => 'Partial';

  @override
  String get finished => 'Finished';

  @override
  String get completed => 'Completed';

  @override
  String get freePlan => 'Free plan';

  @override
  String get free => 'FREE';

  @override
  String get vip => 'VIP';

  @override
  String get sound => 'Sound';

  @override
  String get vibration => 'Vibration';

  @override
  String get keepScreenAwake => 'Keep screen awake';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System default';

  @override
  String get english => 'English';

  @override
  String get russian => 'Русский';

  @override
  String get timer => 'Timer';

  @override
  String get breakLabel => 'Break';

  @override
  String get cycles => 'Cycles';

  @override
  String get chooseTimeDescription =>
      'Choose a time and give it your full attention.';

  @override
  String get custom => 'Custom';

  @override
  String get customTime => 'Custom time';

  @override
  String get minutesInput => 'Minutes';

  @override
  String get cancel => 'Cancel';

  @override
  String get set => 'Set';

  @override
  String get completedTimeEmpty => 'Your completed time will appear here.';

  @override
  String get focusDescription => 'Focused time followed by a quiet break.';

  @override
  String get sessionPlan => 'Session plan';

  @override
  String cycleProgress(int current, int total) {
    return 'Cycle $current of $total';
  }

  @override
  String get sessionComplete => 'Session complete';

  @override
  String get focusComplete => 'Focus complete';

  @override
  String get statsDescription =>
      'Time as it happened. Nothing more, nothing less.';

  @override
  String get bestDay => 'Best day';

  @override
  String bestDayWithDate(String date) {
    return 'Best day · $date';
  }

  @override
  String get averagePerActiveDay => 'Average per active day';

  @override
  String get sessions => 'Sessions';

  @override
  String get partialSessions => 'Partial sessions';

  @override
  String get noSessionsYet => 'No sessions yet.';

  @override
  String get flipFocusUser => 'Flip Focus user';

  @override
  String get personalize => 'Personalize';

  @override
  String get darkGrey => 'Dark Grey';

  @override
  String get softLight => 'Soft Light';

  @override
  String get cleanGrey => 'Clean Grey';

  @override
  String get amberGold => 'Amber Gold';

  @override
  String get vipThemeCollection => 'VIP theme collection';

  @override
  String get upgradeToVip => 'Unlock VIP';

  @override
  String get vipUnlocked => 'VIP unlocked';

  @override
  String get vipDescriptionReal =>
      'Unlock the Amber Gold theme with a one-time purchase.';

  @override
  String get vipUnlockedDescription =>
      'The Amber Gold theme is available in Personalize → Themes.';

  @override
  String get signInToUpgrade =>
      'Sign in to your account first to purchase VIP.';

  @override
  String get purchasePending => 'Finishing purchase...';

  @override
  String get localDataOnly => 'Local data only';

  @override
  String get privacyIntro =>
      'This policy describes how Flip Focus handles data in the current beta.';

  @override
  String get privacyAccountsOptional =>
      'Creating an account is optional. Flip Focus works fully offline without one.';

  @override
  String get privacyLocalStorage =>
      'Timer sessions, focus sessions, statistics, theme, language, and settings always stay on the user\'s device first, whether or not an account exists.';

  @override
  String get privacyDataStoredOnServer =>
      'If you create an account, the server stores your email address, a hashed password (never the plain-text password), and your timer/focus session history.';

  @override
  String get privacyBackendSync =>
      'Signed-in sessions sync to our server so your history is available if you sign in on another device. This only happens after you explicitly create an account or sign in.';

  @override
  String get privacyAccountDeletion =>
      'You can permanently delete your account and all of its server-side data at any time from Account -> Delete account.';

  @override
  String get privacyNoPayments =>
      'Payments, subscriptions, and VIP purchases are not available in this beta.';

  @override
  String get privacyNoAnalytics =>
      'The app does not include analytics or crash reporting.';

  @override
  String get privacyLocalDeviceApis =>
      'Sound, vibration, and keep-screen-awake use local device APIs where supported.';

  @override
  String get privacyFutureFeatures =>
      'If payments, analytics, or crash reporting are added later, this policy must be updated first.';

  @override
  String get privacyNoSale => 'The app does not sell personal data.';

  @override
  String get privacyFutureUpdate =>
      'You can delete local data on this device by clearing app data or uninstalling the app; this is separate from deleting your account on the server.';

  @override
  String durationMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
      one: '1 min',
      zero: '0 min',
    );
    return '$_temp0';
  }

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h',
      one: '1 h',
    );
    return '$_temp0';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String minutesValue(int count) {
    return '$count min';
  }

  @override
  String get customTimeInvalid => 'Enter a number between 1 and 1440.';

  @override
  String get history => 'History';

  @override
  String get viewAll => 'View all';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAll => 'Delete all';

  @override
  String get deleteSessionConfirmTitle => 'Delete this session?';

  @override
  String get deleteSessionConfirmMessage =>
      'This removes the session from your local history. This can\'t be undone.';

  @override
  String get deleteAllConfirmTitle => 'Delete all sessions?';

  @override
  String get deleteAllConfirmMessage =>
      'This removes all local timer and focus history. This can\'t be undone.';

  @override
  String get sessionDeleted => 'Session deleted';

  @override
  String get allSessionsDeleted => 'All sessions deleted';

  @override
  String get historyEmpty =>
      'No sessions yet. Finished and stopped sessions appear here.';

  @override
  String get resumeSessionTitle => 'Continue your session?';

  @override
  String get resumeSessionMessage =>
      'Flip Focus found an unfinished session that didn\'t get saved last time.';

  @override
  String get resumeAction => 'Continue';

  @override
  String get discardAction => 'Discard';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get alreadyHaveAccount => 'Already have an account? Sign in';

  @override
  String get needAccount => 'Need an account? Create one';

  @override
  String signedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get signOut => 'Sign out';

  @override
  String get accountSyncNote =>
      'Sessions saved from now on will sync to your account across devices.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirmTitle => 'Delete your account?';

  @override
  String get deleteAccountConfirmMessage =>
      'This permanently deletes your account and all sessions stored on the server. Local history on this device is not affected unless you also clear it from History. Enter your password to confirm.';

  @override
  String get accountDeleted => 'Account deleted.';
}
