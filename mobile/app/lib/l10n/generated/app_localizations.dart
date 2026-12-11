import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Divvit'**
  String get appTitle;

  /// No description provided for @brandName.
  ///
  /// In en, this message translates to:
  /// **'divvit'**
  String get brandName;

  /// No description provided for @brandTagline.
  ///
  /// In en, this message translates to:
  /// **'budget • track • split'**
  String get brandTagline;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart Spending'**
  String get welcomeTitle;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage personal expenses, split bills effortlessly with friends, and stay stress-free.'**
  String get welcomeDescription;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back!'**
  String get loginTitle;

  /// No description provided for @loginSubtitlePassword.
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your budget and split balances'**
  String get loginSubtitlePassword;

  /// No description provided for @loginSubtitleCode.
  ///
  /// In en, this message translates to:
  /// **'Sign in password-free with a secure email code'**
  String get loginSubtitleCode;

  /// No description provided for @loginCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Code'**
  String get loginCodeTitle;

  /// No description provided for @loginCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {email}'**
  String loginCodeSubtitle(String email);

  /// No description provided for @signupTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get signupTitle;

  /// No description provided for @signupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to join Divvit and manage expenses'**
  String get signupSubtitle;

  /// No description provided for @signupCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Email'**
  String get signupCodeTitle;

  /// No description provided for @signupCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit verification code sent to {email}'**
  String signupCodeSubtitle(String email);

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Yash Raj'**
  String get fullNameHint;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @usernameHint.
  ///
  /// In en, this message translates to:
  /// **'yashraj'**
  String get usernameHint;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'••••••••'**
  String get passwordHint;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneLabel;

  /// No description provided for @optionalLabel.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get optionalLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'+91 98765 43210'**
  String get phoneHint;

  /// No description provided for @usernameChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking availability...'**
  String get usernameChecking;

  /// No description provided for @usernameAvailable.
  ///
  /// In en, this message translates to:
  /// **'@{username} is available'**
  String usernameAvailable(String username);

  /// No description provided for @usernameUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Username is not available'**
  String get usernameUnavailable;

  /// No description provided for @signInWithPasswordInstead.
  ///
  /// In en, this message translates to:
  /// **'Sign in with password instead'**
  String get signInWithPasswordInstead;

  /// No description provided for @forgotPasswordUseCode.
  ///
  /// In en, this message translates to:
  /// **'Forgot password? Sign in with Email OTP'**
  String get forgotPasswordUseCode;

  /// No description provided for @continueToVerification.
  ///
  /// In en, this message translates to:
  /// **'Continue to Verification'**
  String get continueToVerification;

  /// No description provided for @verifyAndCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Verify & Create Account'**
  String get verifyAndCreateAccount;

  /// No description provided for @sendVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Send Verification Code'**
  String get sendVerificationCode;

  /// No description provided for @verifyAndSignIn.
  ///
  /// In en, this message translates to:
  /// **'Verify & Sign In'**
  String get verifyAndSignIn;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get processing;

  /// No description provided for @codeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Code sent to'**
  String get codeSentTo;

  /// No description provided for @changeDetails.
  ///
  /// In en, this message translates to:
  /// **'Change details'**
  String get changeDetails;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get changeEmail;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get resendCode;

  /// No description provided for @resendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String resendCodeIn(int seconds);

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get noAccountPrompt;

  /// No description provided for @haveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccountPrompt;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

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

  /// No description provided for @verificationCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit verification code'**
  String get verificationCodeLabel;

  /// No description provided for @errorNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get errorNameRequired;

  /// No description provided for @errorUsernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a username'**
  String get errorUsernameRequired;

  /// No description provided for @errorUsernameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Username must be 3-20 characters: letters, numbers or underscore'**
  String get errorUsernameInvalid;

  /// No description provided for @errorEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address'**
  String get errorEmailRequired;

  /// No description provided for @errorPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get errorPasswordRequired;

  /// No description provided for @errorPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get errorPasswordTooShort;

  /// No description provided for @errorCodeIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get errorCodeIncomplete;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your connection.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to answer. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorServer;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get errorSessionExpired;

  /// No description provided for @errorStorage.
  ///
  /// In en, this message translates to:
  /// **'Could not read or save data on this device.'**
  String get errorStorage;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabSplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get tabSplit;

  /// No description provided for @tabFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get tabFriends;

  /// No description provided for @tabAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get tabAnalytics;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @screenNotBuiltYet.
  ///
  /// In en, this message translates to:
  /// **'This screen is not built yet.'**
  String get screenNotBuiltYet;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile & account'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your session and settings'**
  String get profileSubtitle;

  /// No description provided for @activeSession.
  ///
  /// In en, this message translates to:
  /// **'Active session'**
  String get activeSession;

  /// No description provided for @userHandle.
  ///
  /// In en, this message translates to:
  /// **'@{username}'**
  String userHandle(String username);

  /// No description provided for @userHandleWithTag.
  ///
  /// In en, this message translates to:
  /// **'@{username}#{tag}'**
  String userHandleWithTag(String username, String tag);

  /// No description provided for @emailRowLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailRowLabel;

  /// No description provided for @phoneRowLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneRowLabel;

  /// No description provided for @notProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided;

  /// No description provided for @managementShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Management shortcuts'**
  String get managementShortcuts;

  /// No description provided for @shortcutSplitLabel.
  ///
  /// In en, this message translates to:
  /// **'Split expenses'**
  String get shortcutSplitLabel;

  /// No description provided for @shortcutSplitCaption.
  ///
  /// In en, this message translates to:
  /// **'Groups & shared bills'**
  String get shortcutSplitCaption;

  /// No description provided for @shortcutFriendsLabel.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get shortcutFriendsLabel;

  /// No description provided for @shortcutFriendsCaption.
  ///
  /// In en, this message translates to:
  /// **'Manage connections'**
  String get shortcutFriendsCaption;

  /// No description provided for @shortcutAnalyticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get shortcutAnalyticsLabel;

  /// No description provided for @shortcutAnalyticsCaption.
  ///
  /// In en, this message translates to:
  /// **'Trends & breakdown'**
  String get shortcutAnalyticsCaption;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose light, dark or follow your device'**
  String get appearanceSubtitle;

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

  /// No description provided for @sessionSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Session security'**
  String get sessionSecurityTitle;

  /// No description provided for @sessionSecurityBody.
  ///
  /// In en, this message translates to:
  /// **'Log out to disconnect active live synchronization and clear your local credentials on this device.'**
  String get sessionSecurityBody;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @logOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get logOutQuestion;

  /// No description provided for @logOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, log out'**
  String get logOutConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @pageNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFoundTitle;

  /// No description provided for @pageNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This page doesn\'t exist or has moved.'**
  String get pageNotFoundBody;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get goHome;

  /// No description provided for @errorIdentifierRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter an email or username'**
  String get errorIdentifierRequired;

  /// No description provided for @errorAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount more than 0'**
  String get errorAmountInvalid;

  /// No description provided for @errorBudgetDates.
  ///
  /// In en, this message translates to:
  /// **'End date must be on or after start date.'**
  String get errorBudgetDates;

  /// No description provided for @errorBudgetLimit.
  ///
  /// In en, this message translates to:
  /// **'Please enter a budget limit greater than 0.'**
  String get errorBudgetLimit;

  /// No description provided for @noticeFriendRequestReceived.
  ///
  /// In en, this message translates to:
  /// **'You have received a new friend request!'**
  String get noticeFriendRequestReceived;

  /// No description provided for @noticeFriendRequestAccepted.
  ///
  /// In en, this message translates to:
  /// **'Your friend request was accepted!'**
  String get noticeFriendRequestAccepted;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline · showing saved data'**
  String get offlineBanner;

  /// No description provided for @pendingSyncCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change waiting to sync} other{{count} changes waiting to sync}}'**
  String pendingSyncCount(int count);

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @budgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budgetTitle;

  /// No description provided for @budgetSettings.
  ///
  /// In en, this message translates to:
  /// **'Budget settings'**
  String get budgetSettings;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'{start} → {end}'**
  String dateRange(String start, String end);

  /// No description provided for @todaysAllowance.
  ///
  /// In en, this message translates to:
  /// **'Today\'s allowance'**
  String get todaysAllowance;

  /// No description provided for @underBudget.
  ///
  /// In en, this message translates to:
  /// **'Under budget'**
  String get underBudget;

  /// No description provided for @overBudget.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get overBudget;

  /// No description provided for @amountOfLimit.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {limit}'**
  String amountOfLimit(String spent, String limit);

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{count} days left}}'**
  String daysLeft(int count);

  /// No description provided for @budgetTapToFilter.
  ///
  /// In en, this message translates to:
  /// **'Tap to see expenses in this budget'**
  String get budgetTapToFilter;

  /// No description provided for @budgetTapToShowAll.
  ///
  /// In en, this message translates to:
  /// **'Showing budget expenses · tap to show all'**
  String get budgetTapToShowAll;

  /// No description provided for @noActiveBudget.
  ///
  /// In en, this message translates to:
  /// **'No active budget'**
  String get noActiveBudget;

  /// No description provided for @noActiveBudgetBody.
  ///
  /// In en, this message translates to:
  /// **'Set up a budget with a date range to track your spending.'**
  String get noActiveBudgetBody;

  /// No description provided for @createBudget.
  ///
  /// In en, this message translates to:
  /// **'Create Budget'**
  String get createBudget;

  /// No description provided for @spentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Spent this month'**
  String get spentThisMonth;

  /// No description provided for @versusMonth.
  ///
  /// In en, this message translates to:
  /// **'vs {month}'**
  String versusMonth(String month);

  /// No description provided for @sameAsMonth.
  ///
  /// In en, this message translates to:
  /// **'Same as {month}'**
  String sameAsMonth(String month);

  /// No description provided for @higherVersusMonth.
  ///
  /// In en, this message translates to:
  /// **'{percent}% higher vs {month}'**
  String higherVersusMonth(String percent, String month);

  /// No description provided for @lowerVersusMonth.
  ///
  /// In en, this message translates to:
  /// **'{percent}% lower vs {month}'**
  String lowerVersusMonth(String percent, String month);

  /// No description provided for @categoryShare.
  ///
  /// In en, this message translates to:
  /// **'{name} {percent}%'**
  String categoryShare(String name, String percent);

  /// No description provided for @spendingByCategory.
  ///
  /// In en, this message translates to:
  /// **'Spending by category'**
  String get spendingByCategory;

  /// No description provided for @spentSoFarChart.
  ///
  /// In en, this message translates to:
  /// **'Running total of spending this month'**
  String get spentSoFarChart;

  /// No description provided for @analyticsLink.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsLink;

  /// No description provided for @transactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get transactionsTitle;

  /// No description provided for @budgetExpensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget expenses'**
  String get budgetExpensesTitle;

  /// No description provided for @budgetExpensesSummary.
  ///
  /// In en, this message translates to:
  /// **'{start} → {end} · {amount} spent'**
  String budgetExpensesSummary(String start, String end, String amount);

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAll;

  /// No description provided for @couldNotLoadTransactions.
  ///
  /// In en, this message translates to:
  /// **'Could not load transactions'**
  String get couldNotLoadTransactions;

  /// No description provided for @noTransactionsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No transactions this month'**
  String get noTransactionsThisMonth;

  /// No description provided for @noBudgetExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses in this budget yet'**
  String get noBudgetExpenses;

  /// No description provided for @addFirstExpenseHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + below to add your first expense'**
  String get addFirstExpenseHint;

  /// No description provided for @chipSplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get chipSplit;

  /// No description provided for @chipNotInBudget.
  ///
  /// In en, this message translates to:
  /// **'Not in budget'**
  String get chipNotInBudget;

  /// No description provided for @chipNotSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced'**
  String get chipNotSynced;

  /// No description provided for @chipSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get chipSyncFailed;

  /// No description provided for @chipChangedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Changed elsewhere'**
  String get chipChangedElsewhere;

  /// No description provided for @feedLent.
  ///
  /// In en, this message translates to:
  /// **'Lent {amount}'**
  String feedLent(String amount);

  /// No description provided for @feedYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get feedYouOwe;

  /// No description provided for @feedSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get feedSettled;

  /// No description provided for @feedNotSplit.
  ///
  /// In en, this message translates to:
  /// **'Not split'**
  String get feedNotSplit;

  /// No description provided for @addTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get addTransaction;

  /// No description provided for @viewGroup.
  ///
  /// In en, this message translates to:
  /// **'View group in split'**
  String get viewGroup;

  /// No description provided for @editTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get editTransaction;

  /// No description provided for @deleteTransaction.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction'**
  String get deleteTransaction;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @deleteTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction?'**
  String get deleteTransactionTitle;

  /// No description provided for @deleteTransactionBody.
  ///
  /// In en, this message translates to:
  /// **'This removes it for everyone involved.'**
  String get deleteTransactionBody;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @transactionDeleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted'**
  String get transactionDeleted;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnexpected;

  /// No description provided for @formAddTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get formAddTransaction;

  /// No description provided for @formEditTransaction.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get formEditTransaction;

  /// No description provided for @typeExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get typeExpense;

  /// No description provided for @typeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get typeIncome;

  /// No description provided for @typeSplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get typeSplit;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @amountHint.
  ///
  /// In en, this message translates to:
  /// **'0 (or 120+80)'**
  String get amountHint;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'What was it for?'**
  String get descriptionLabel;

  /// No description provided for @optionalSuffix.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get optionalSuffix;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Chai tapri, Auto fare, Blinkit'**
  String get descriptionHint;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// No description provided for @dateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateYesterday;

  /// No description provided for @datePick.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get datePick;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @countInBudget.
  ///
  /// In en, this message translates to:
  /// **'Count in budget'**
  String get countInBudget;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @addExpenseButton.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpenseButton;

  /// No description provided for @addIncomeButton.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get addIncomeButton;

  /// No description provided for @operatorPlus.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get operatorPlus;

  /// No description provided for @operatorMinus.
  ///
  /// In en, this message translates to:
  /// **'Subtract'**
  String get operatorMinus;

  /// No description provided for @operatorTimes.
  ///
  /// In en, this message translates to:
  /// **'Multiply'**
  String get operatorTimes;

  /// No description provided for @operatorDivide.
  ///
  /// In en, this message translates to:
  /// **'Divide'**
  String get operatorDivide;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction details'**
  String get detailsTitle;

  /// No description provided for @detailType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get detailType;

  /// No description provided for @detailCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get detailCategory;

  /// No description provided for @detailDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get detailDate;

  /// No description provided for @detailTimeAdded.
  ///
  /// In en, this message translates to:
  /// **'Time added'**
  String get detailTimeAdded;

  /// No description provided for @detailCountsInBudget.
  ///
  /// In en, this message translates to:
  /// **'Counts in budget'**
  String get detailCountsInBudget;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @typePersonalLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get typePersonalLabel;

  /// No description provided for @transactionNotFound.
  ///
  /// In en, this message translates to:
  /// **'This transaction no longer exists'**
  String get transactionNotFound;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @viewSplitDetails.
  ///
  /// In en, this message translates to:
  /// **'Open split details'**
  String get viewSplitDetails;

  /// No description provided for @budgetSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget settings'**
  String get budgetSettingsTitle;

  /// No description provided for @budgetCycles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cycle} other{{count} cycles}}'**
  String budgetCycles(int count);

  /// No description provided for @newBudgetTarget.
  ///
  /// In en, this message translates to:
  /// **'New budget target'**
  String get newBudgetTarget;

  /// No description provided for @newBudgetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set spending limit for your chosen period'**
  String get newBudgetSubtitle;

  /// No description provided for @durationPresets.
  ///
  /// In en, this message translates to:
  /// **'Duration presets'**
  String get durationPresets;

  /// No description provided for @presetThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get presetThisMonth;

  /// No description provided for @presetNext30.
  ///
  /// In en, this message translates to:
  /// **'Next 30 days'**
  String get presetNext30;

  /// No description provided for @presetNext14.
  ///
  /// In en, this message translates to:
  /// **'Next 14 days'**
  String get presetNext14;

  /// No description provided for @presetNext7.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get presetNext7;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @totalLimit.
  ///
  /// In en, this message translates to:
  /// **'Total limit'**
  String get totalLimit;

  /// No description provided for @budgetSummaryDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String budgetSummaryDays(int count);

  /// No description provided for @budgetSummaryDaily.
  ///
  /// In en, this message translates to:
  /// **'{amount} per day'**
  String budgetSummaryDaily(String amount);

  /// No description provided for @budgetOverlapWarning.
  ///
  /// In en, this message translates to:
  /// **'This overlaps another budget. Home shows only one at a time.'**
  String get budgetOverlapWarning;

  /// No description provided for @saveBudget.
  ///
  /// In en, this message translates to:
  /// **'Save budget'**
  String get saveBudget;

  /// No description provided for @budgetSaved.
  ///
  /// In en, this message translates to:
  /// **'Budget saved'**
  String get budgetSaved;

  /// No description provided for @savedBudgets.
  ///
  /// In en, this message translates to:
  /// **'Saved budgets'**
  String get savedBudgets;

  /// No description provided for @noBudgetsYet.
  ///
  /// In en, this message translates to:
  /// **'No budgets saved yet'**
  String get noBudgetsYet;

  /// No description provided for @noBudgetsBody.
  ///
  /// In en, this message translates to:
  /// **'Create your first spending limit above to track daily allowances.'**
  String get noBudgetsBody;

  /// No description provided for @phaseActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get phaseActive;

  /// No description provided for @phaseUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get phaseUpcoming;

  /// No description provided for @phasePast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get phasePast;

  /// No description provided for @budgetSpentOfLimit.
  ///
  /// In en, this message translates to:
  /// **'{spent} spent'**
  String budgetSpentOfLimit(String spent);

  /// No description provided for @deleteBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete budget?'**
  String get deleteBudgetTitle;

  /// No description provided for @deleteBudgetBody.
  ///
  /// In en, this message translates to:
  /// **'The expenses stay; only this budget period is removed.'**
  String get deleteBudgetBody;

  /// No description provided for @deleteBudgetLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete budget'**
  String get deleteBudgetLabel;

  /// No description provided for @friendsHub.
  ///
  /// In en, this message translates to:
  /// **'Friends hub'**
  String get friendsHub;

  /// No description provided for @friendsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 friend} other{{count} friends}}'**
  String friendsCount(int count);

  /// No description provided for @addFriend.
  ///
  /// In en, this message translates to:
  /// **'Add friend'**
  String get addFriend;

  /// No description provided for @friendIdentifierHint.
  ///
  /// In en, this message translates to:
  /// **'Email or username'**
  String get friendIdentifierHint;

  /// No description provided for @sendInvite.
  ///
  /// In en, this message translates to:
  /// **'Send invite'**
  String get sendInvite;

  /// No description provided for @friendRequestSentTo.
  ///
  /// In en, this message translates to:
  /// **'Friend request sent to {name}'**
  String friendRequestSentTo(String name);

  /// No description provided for @friendsTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Friends ({count})'**
  String friendsTabLabel(int count);

  /// No description provided for @pendingTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending ({count})'**
  String pendingTabLabel(int count);

  /// No description provided for @noFriendsYet.
  ///
  /// In en, this message translates to:
  /// **'No friends added yet.'**
  String get noFriendsYet;

  /// No description provided for @noFriendsHint.
  ///
  /// In en, this message translates to:
  /// **'Invite someone with their email or username above!'**
  String get noFriendsHint;

  /// No description provided for @friendActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get friendActive;

  /// No description provided for @receivedRequests.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get receivedRequests;

  /// No description provided for @sentRequests.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sentRequests;

  /// No description provided for @awaitingResponse.
  ///
  /// In en, this message translates to:
  /// **'Awaiting response'**
  String get awaitingResponse;

  /// No description provided for @noPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending friendship requests.'**
  String get noPendingRequests;

  /// No description provided for @acceptRequest.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptRequest;

  /// No description provided for @rejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get rejectRequest;

  /// No description provided for @friendsConnected.
  ///
  /// In en, this message translates to:
  /// **'You and {name} can now split expenses together'**
  String friendsConnected(String name);

  /// No description provided for @friendRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get friendRequestRejected;

  /// No description provided for @couldNotLoadFriends.
  ///
  /// In en, this message translates to:
  /// **'Could not load friends'**
  String get couldNotLoadFriends;

  /// No description provided for @splitTitle.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get splitTitle;

  /// No description provided for @youLent.
  ///
  /// In en, this message translates to:
  /// **'You Lent'**
  String get youLent;

  /// No description provided for @youOwe.
  ///
  /// In en, this message translates to:
  /// **'You Owe'**
  String get youOwe;

  /// No description provided for @netTotal.
  ///
  /// In en, this message translates to:
  /// **'Net total'**
  String get netTotal;

  /// No description provided for @addGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get addGroup;

  /// No description provided for @addSplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get addSplit;

  /// No description provided for @noGroupsYet.
  ///
  /// In en, this message translates to:
  /// **'No groups yet'**
  String get noGroupsYet;

  /// No description provided for @createFirstGroup.
  ///
  /// In en, this message translates to:
  /// **'Create your first group'**
  String get createFirstGroup;

  /// No description provided for @groupOwedToYou.
  ///
  /// In en, this message translates to:
  /// **'Owed to you +{amount}'**
  String groupOwedToYou(String amount);

  /// No description provided for @groupYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe -{amount}'**
  String groupYouOwe(String amount);

  /// No description provided for @groupSettledUp.
  ///
  /// In en, this message translates to:
  /// **'Settled up'**
  String get groupSettledUp;

  /// No description provided for @groupTotalSpent.
  ///
  /// In en, this message translates to:
  /// **'{amount} spent'**
  String groupTotalSpent(String amount);

  /// No description provided for @createGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create group'**
  String get createGroupTitle;

  /// No description provided for @groupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupNameLabel;

  /// No description provided for @groupNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Goa Trip'**
  String get groupNameHint;

  /// No description provided for @groupDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get groupDescriptionLabel;

  /// No description provided for @groupAddFriends.
  ///
  /// In en, this message translates to:
  /// **'Add friends'**
  String get groupAddFriends;

  /// No description provided for @groupNoFriends.
  ///
  /// In en, this message translates to:
  /// **'You have no friends yet. Add some on the Friends tab.'**
  String get groupNoFriends;

  /// No description provided for @groupNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a group name'**
  String get groupNameRequired;

  /// No description provided for @createGroupButton.
  ///
  /// In en, this message translates to:
  /// **'Create group'**
  String get createGroupButton;

  /// No description provided for @couldNotLoadSplit.
  ///
  /// In en, this message translates to:
  /// **'Could not load groups'**
  String get couldNotLoadSplit;

  /// No description provided for @memberCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String memberCount(int count);

  /// No description provided for @addMember.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get addMember;

  /// No description provided for @addMemberNoFriends.
  ///
  /// In en, this message translates to:
  /// **'All your friends are already in this group.'**
  String get addMemberNoFriends;

  /// No description provided for @leaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get leaveGroup;

  /// No description provided for @deleteGroup.
  ///
  /// In en, this message translates to:
  /// **'Delete group'**
  String get deleteGroup;

  /// No description provided for @leaveGroupBody.
  ///
  /// In en, this message translates to:
  /// **'You will no longer see this group. Your balance must be settled first.'**
  String get leaveGroupBody;

  /// No description provided for @deleteGroupBody.
  ///
  /// In en, this message translates to:
  /// **'Its expenses are kept as non-group expenses. This cannot be undone.'**
  String get deleteGroupBody;

  /// No description provided for @groupMenu.
  ///
  /// In en, this message translates to:
  /// **'Group menu'**
  String get groupMenu;

  /// No description provided for @settleUp.
  ///
  /// In en, this message translates to:
  /// **'Settle Up'**
  String get settleUp;

  /// No description provided for @balancesTitle.
  ///
  /// In en, this message translates to:
  /// **'Balances'**
  String get balancesTitle;

  /// No description provided for @simplifyDebts.
  ///
  /// In en, this message translates to:
  /// **'Simplify debts'**
  String get simplifyDebts;

  /// No description provided for @simplifyInfoOn.
  ///
  /// In en, this message translates to:
  /// **'Balances are netted across the whole group, so everyone makes the fewest possible payments. You may pay someone who didn\'t share that expense with you.'**
  String get simplifyInfoOn;

  /// No description provided for @simplifyInfoOff.
  ///
  /// In en, this message translates to:
  /// **'Each person settles only with the people they actually shared expenses with.'**
  String get simplifyInfoOff;

  /// No description provided for @debtYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe {name} {amount}'**
  String debtYouOwe(String name, String amount);

  /// No description provided for @debtOwesYou.
  ///
  /// In en, this message translates to:
  /// **'{name} owes you {amount}'**
  String debtOwesYou(String name, String amount);

  /// No description provided for @debtOwes.
  ///
  /// In en, this message translates to:
  /// **'{from} owes {to} {amount}'**
  String debtOwes(String from, String to, String amount);

  /// No description provided for @payAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String payAmount(String amount);

  /// No description provided for @recordPaymentReceived.
  ///
  /// In en, this message translates to:
  /// **'Record payment received'**
  String get recordPaymentReceived;

  /// No description provided for @allSettledUp.
  ///
  /// In en, this message translates to:
  /// **'Everyone is all settled up in this group!'**
  String get allSettledUp;

  /// No description provided for @groupExpensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get groupExpensesTitle;

  /// No description provided for @noGroupExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses in this group yet'**
  String get noGroupExpenses;

  /// No description provided for @paidByName.
  ///
  /// In en, this message translates to:
  /// **'{name} paid {amount}'**
  String paidByName(String name, String amount);

  /// No description provided for @rowYouLent.
  ///
  /// In en, this message translates to:
  /// **'you lent {amount}'**
  String rowYouLent(String amount);

  /// No description provided for @rowAllSettled.
  ///
  /// In en, this message translates to:
  /// **'all settled'**
  String get rowAllSettled;

  /// No description provided for @rowYouOweAmount.
  ///
  /// In en, this message translates to:
  /// **'you owe {amount}'**
  String rowYouOweAmount(String amount);

  /// No description provided for @rowSettled.
  ///
  /// In en, this message translates to:
  /// **'settled'**
  String get rowSettled;

  /// No description provided for @rowNotInvolved.
  ///
  /// In en, this message translates to:
  /// **'not involved'**
  String get rowNotInvolved;

  /// No description provided for @rowYouPaid.
  ///
  /// In en, this message translates to:
  /// **'you paid {amount}'**
  String rowYouPaid(String amount);

  /// No description provided for @rowYouReceived.
  ///
  /// In en, this message translates to:
  /// **'you received'**
  String get rowYouReceived;

  /// No description provided for @rowPayment.
  ///
  /// In en, this message translates to:
  /// **'payment'**
  String get rowPayment;

  /// No description provided for @groupNotFound.
  ///
  /// In en, this message translates to:
  /// **'This group no longer exists'**
  String get groupNotFound;

  /// No description provided for @settleUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Settle up'**
  String get settleUpTitle;

  /// No description provided for @settleUpNote.
  ///
  /// In en, this message translates to:
  /// **'This only records a payment made elsewhere. No money moves.'**
  String get settleUpNote;

  /// No description provided for @settlePaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get settlePaidBy;

  /// No description provided for @settlePaidTo.
  ///
  /// In en, this message translates to:
  /// **'Paid to'**
  String get settlePaidTo;

  /// No description provided for @settleAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get settleAmount;

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPayment;

  /// No description provided for @paymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get paymentRecorded;

  /// No description provided for @youLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youLabel;

  /// No description provided for @groupMissingError.
  ///
  /// In en, this message translates to:
  /// **'Could not update the group'**
  String get groupMissingError;

  /// No description provided for @splitDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Split expense'**
  String get splitDetailTitle;

  /// No description provided for @summaryYouLent.
  ///
  /// In en, this message translates to:
  /// **'You lent {amount}'**
  String summaryYouLent(String amount);

  /// No description provided for @summaryYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe {amount}'**
  String summaryYouOwe(String amount);

  /// No description provided for @summaryEveryoneSettled.
  ///
  /// In en, this message translates to:
  /// **'Everyone settled'**
  String get summaryEveryoneSettled;

  /// No description provided for @summaryYourShareSettled.
  ///
  /// In en, this message translates to:
  /// **'Your share is settled'**
  String get summaryYourShareSettled;

  /// No description provided for @summaryNotSplit.
  ///
  /// In en, this message translates to:
  /// **'Not split'**
  String get summaryNotSplit;

  /// No description provided for @summaryNotInvolved.
  ///
  /// In en, this message translates to:
  /// **'You are not involved'**
  String get summaryNotInvolved;

  /// No description provided for @paidByTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get paidByTitle;

  /// No description provided for @paidToTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid to'**
  String get paidToTitle;

  /// No description provided for @splitBetween.
  ///
  /// In en, this message translates to:
  /// **'Split between ({count})'**
  String splitBetween(int count);

  /// No description provided for @sharePaidOwn.
  ///
  /// In en, this message translates to:
  /// **'Paid · own share'**
  String get sharePaidOwn;

  /// No description provided for @shareSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get shareSettled;

  /// No description provided for @shareOwes.
  ///
  /// In en, this message translates to:
  /// **'Owes {name}'**
  String shareOwes(String name);

  /// No description provided for @settleMyShare.
  ///
  /// In en, this message translates to:
  /// **'Settle my share'**
  String get settleMyShare;

  /// No description provided for @markAsReceived.
  ///
  /// In en, this message translates to:
  /// **'Mark as received'**
  String get markAsReceived;

  /// No description provided for @settleShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark this share as paid?'**
  String get settleShareTitle;

  /// No description provided for @settleShareBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get settleShareBody;

  /// No description provided for @deleteSplitBody.
  ///
  /// In en, this message translates to:
  /// **'This action is permanent and will recalculate balances for everyone.'**
  String get deleteSplitBody;

  /// No description provided for @expenseNotFound.
  ///
  /// In en, this message translates to:
  /// **'Expense not found'**
  String get expenseNotFound;

  /// No description provided for @groupLabel.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get groupLabel;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsTitle;

  /// No description provided for @tabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabOverview;

  /// No description provided for @tabTrends.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get tabTrends;

  /// No description provided for @tabBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get tabBudget;

  /// No description provided for @statSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get statSpent;

  /// No description provided for @statIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get statIncome;

  /// No description provided for @statSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get statSaved;

  /// No description provided for @whatStandsOut.
  ///
  /// In en, this message translates to:
  /// **'What stands out'**
  String get whatStandsOut;

  /// No description provided for @insightNoSpending.
  ///
  /// In en, this message translates to:
  /// **'No spending recorded this month yet.'**
  String get insightNoSpending;

  /// No description provided for @insightMore.
  ///
  /// In en, this message translates to:
  /// **'You spent {percent}% more than last month ({amount} more).'**
  String insightMore(String percent, String amount);

  /// No description provided for @insightLess.
  ///
  /// In en, this message translates to:
  /// **'You spent {percent}% less than last month ({amount} less).'**
  String insightLess(String percent, String amount);

  /// No description provided for @insightSame.
  ///
  /// In en, this message translates to:
  /// **'Your spending is about the same as last month.'**
  String get insightSame;

  /// No description provided for @insightTopCategory.
  ///
  /// In en, this message translates to:
  /// **'{name} is your biggest category: {percent}% of spending ({amount}).'**
  String insightTopCategory(String name, String percent, String amount);

  /// No description provided for @insightJump.
  ///
  /// In en, this message translates to:
  /// **'{name} is up {percent}% compared with last month.'**
  String insightJump(String name, String percent);

  /// No description provided for @insightBusiestDay.
  ///
  /// In en, this message translates to:
  /// **'You usually spend the most on {day}s (about {amount} a day).'**
  String insightBusiestDay(String day, String amount);

  /// No description provided for @insightSaved.
  ///
  /// In en, this message translates to:
  /// **'You saved {percent}% of your income this month. Nice.'**
  String insightSaved(String percent);

  /// No description provided for @insightOverspent.
  ///
  /// In en, this message translates to:
  /// **'You spent {amount} more than you earned this month.'**
  String insightOverspent(String amount);

  /// No description provided for @insightBudgetOver.
  ///
  /// In en, this message translates to:
  /// **'You are {amount} over your budget.'**
  String insightBudgetOver(String amount);

  /// No description provided for @insightBudgetOffPace.
  ///
  /// In en, this message translates to:
  /// **'At this pace you will spend {projected}, which is {over} over budget. Try {safe} a day.'**
  String insightBudgetOffPace(String projected, String over, String safe);

  /// No description provided for @insightBudgetOnTrack.
  ///
  /// In en, this message translates to:
  /// **'You are on track with your budget. You can spend {safe} a day.'**
  String insightBudgetOnTrack(String safe);

  /// No description provided for @chartCategories.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get chartCategories;

  /// No description provided for @chartCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Share of this month\'s spending by category'**
  String get chartCategoriesHint;

  /// No description provided for @chartNoData.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show for this month yet'**
  String get chartNoData;

  /// No description provided for @chartVersusLast.
  ///
  /// In en, this message translates to:
  /// **'This month vs last month'**
  String get chartVersusLast;

  /// No description provided for @chartVersusLastHint.
  ///
  /// In en, this message translates to:
  /// **'Spending by category compared with the month before'**
  String get chartVersusLastHint;

  /// No description provided for @chartSixMonths.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get chartSixMonths;

  /// No description provided for @chartSixMonthsHint.
  ///
  /// In en, this message translates to:
  /// **'Income and spending month by month'**
  String get chartSixMonthsHint;

  /// No description provided for @legendIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get legendIncome;

  /// No description provided for @legendSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get legendSpent;

  /// No description provided for @chartDaily.
  ///
  /// In en, this message translates to:
  /// **'Day by day'**
  String get chartDaily;

  /// No description provided for @chartDailyHint.
  ///
  /// In en, this message translates to:
  /// **'Running total of spending through the month'**
  String get chartDailyHint;

  /// No description provided for @chartWeekdays.
  ///
  /// In en, this message translates to:
  /// **'By weekday'**
  String get chartWeekdays;

  /// No description provided for @chartWeekdaysHint.
  ///
  /// In en, this message translates to:
  /// **'Average spending on days you spent'**
  String get chartWeekdaysHint;

  /// No description provided for @budgetNone.
  ///
  /// In en, this message translates to:
  /// **'No active budget'**
  String get budgetNone;

  /// No description provided for @budgetNoneHint.
  ///
  /// In en, this message translates to:
  /// **'Create a budget to see progress, pace and projection.'**
  String get budgetNoneHint;

  /// No description provided for @budgetProgress.
  ///
  /// In en, this message translates to:
  /// **'Budget progress'**
  String get budgetProgress;

  /// No description provided for @budgetUsedPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% used'**
  String budgetUsedPercent(String percent);

  /// No description provided for @budgetLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get budgetLeft;

  /// No description provided for @budgetSafePerDay.
  ///
  /// In en, this message translates to:
  /// **'Safe per day'**
  String get budgetSafePerDay;

  /// No description provided for @budgetDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'Days left'**
  String get budgetDaysLeft;

  /// No description provided for @budgetProjection.
  ///
  /// In en, this message translates to:
  /// **'Projected spend'**
  String get budgetProjection;

  /// No description provided for @budgetBurn.
  ///
  /// In en, this message translates to:
  /// **'Burn chart'**
  String get budgetBurn;

  /// No description provided for @budgetBurnHint.
  ///
  /// In en, this message translates to:
  /// **'Actual spending against an even pace'**
  String get budgetBurnHint;

  /// No description provided for @legendActual.
  ///
  /// In en, this message translates to:
  /// **'Actual'**
  String get legendActual;

  /// No description provided for @legendIdeal.
  ///
  /// In en, this message translates to:
  /// **'Even pace'**
  String get legendIdeal;

  /// No description provided for @shortcutBudgetCaption.
  ///
  /// In en, this message translates to:
  /// **'Spending limits and allowance'**
  String get shortcutBudgetCaption;

  /// No description provided for @splitFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Split an expense'**
  String get splitFormTitle;

  /// No description provided for @groupExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Add group expense'**
  String get groupExpenseTitle;

  /// No description provided for @splitWithLabel.
  ///
  /// In en, this message translates to:
  /// **'Split with'**
  String get splitWithLabel;

  /// No description provided for @splitWithGroup.
  ///
  /// In en, this message translates to:
  /// **'A group'**
  String get splitWithGroup;

  /// No description provided for @splitWithFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get splitWithFriends;

  /// No description provided for @splitNoGroups.
  ///
  /// In en, this message translates to:
  /// **'You are not in any group yet. Create one on the Split screen.'**
  String get splitNoGroups;

  /// No description provided for @splitNoFriends.
  ///
  /// In en, this message translates to:
  /// **'Add a friend first'**
  String get splitNoFriends;

  /// No description provided for @splitPeopleLabel.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get splitPeopleLabel;

  /// No description provided for @splitSelectEveryone.
  ///
  /// In en, this message translates to:
  /// **'Select everyone'**
  String get splitSelectEveryone;

  /// No description provided for @splitPaidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get splitPaidBy;

  /// No description provided for @splitMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Split method'**
  String get splitMethodLabel;

  /// No description provided for @methodEqual.
  ///
  /// In en, this message translates to:
  /// **'Equally'**
  String get methodEqual;

  /// No description provided for @methodExact.
  ///
  /// In en, this message translates to:
  /// **'Amounts'**
  String get methodExact;

  /// No description provided for @methodPercent.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get methodPercent;

  /// No description provided for @methodShares.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get methodShares;

  /// No description provided for @splitShareHint.
  ///
  /// In en, this message translates to:
  /// **'{amount} each'**
  String splitShareHint(String amount);

  /// No description provided for @splitSummaryEqual.
  ///
  /// In en, this message translates to:
  /// **'Paid by {payer} · split equally'**
  String splitSummaryEqual(String payer);

  /// No description provided for @splitAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add split'**
  String get splitAddButton;

  /// No description provided for @splitChooseWho.
  ///
  /// In en, this message translates to:
  /// **'Choose who to split with'**
  String get splitChooseWho;

  /// No description provided for @splitNobodySelected.
  ///
  /// In en, this message translates to:
  /// **'Select at least one person'**
  String get splitNobodySelected;

  /// No description provided for @splitProblemAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount first'**
  String get splitProblemAmount;

  /// No description provided for @splitProblemExactMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount for everyone'**
  String get splitProblemExactMissing;

  /// No description provided for @splitProblemExactUnder.
  ///
  /// In en, this message translates to:
  /// **'{amount} is still left to assign'**
  String splitProblemExactUnder(String amount);

  /// No description provided for @splitProblemExactOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} too much assigned'**
  String splitProblemExactOver(String amount);

  /// No description provided for @splitProblemPercentMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter a percent for everyone'**
  String get splitProblemPercentMissing;

  /// No description provided for @splitProblemPercentTotal.
  ///
  /// In en, this message translates to:
  /// **'Percentages add up to {percent}%, not 100%'**
  String splitProblemPercentTotal(String percent);

  /// No description provided for @splitProblemShares.
  ///
  /// In en, this message translates to:
  /// **'Shares must be more than 0'**
  String get splitProblemShares;

  /// No description provided for @splitProblemTooSmall.
  ///
  /// In en, this message translates to:
  /// **'The amount is too small to split between this many people'**
  String get splitProblemTooSmall;

  /// No description provided for @splitInputExact.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get splitInputExact;

  /// No description provided for @splitInputPercent.
  ///
  /// In en, this message translates to:
  /// **'%'**
  String get splitInputPercent;

  /// No description provided for @splitInputShares.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get splitInputShares;

  /// No description provided for @tabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tabHistory;

  /// No description provided for @historyMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String historyMonths(int count);

  /// No description provided for @historyTotalSpent.
  ///
  /// In en, this message translates to:
  /// **'Total spent'**
  String get historyTotalSpent;

  /// No description provided for @historyMonthly.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get historyMonthly;

  /// No description provided for @historyMonthlyHint.
  ///
  /// In en, this message translates to:
  /// **'Personal and shared spending, with what you paid for others'**
  String get historyMonthlyHint;

  /// No description provided for @historyByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get historyByCategory;

  /// No description provided for @historyByCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Where your spending went in this period'**
  String get historyByCategoryHint;

  /// No description provided for @historyGroups.
  ///
  /// In en, this message translates to:
  /// **'Your share vs group total'**
  String get historyGroups;

  /// No description provided for @historyGroupsHint.
  ///
  /// In en, this message translates to:
  /// **'What you spent in each group compared with the whole group'**
  String get historyGroupsHint;

  /// No description provided for @historyShareOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{share} of {total}'**
  String historyShareOfTotal(String share, String total);

  /// No description provided for @legendPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get legendPersonal;

  /// No description provided for @legendShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get legendShared;

  /// No description provided for @legendLent.
  ///
  /// In en, this message translates to:
  /// **'Paid for others'**
  String get legendLent;

  /// No description provided for @couldNotLoadHistory.
  ///
  /// In en, this message translates to:
  /// **'Could not load history'**
  String get couldNotLoadHistory;

  /// No description provided for @paymentMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethodLabel;

  /// No description provided for @holdToDelete.
  ///
  /// In en, this message translates to:
  /// **'(hold to delete)'**
  String get holdToDelete;

  /// No description provided for @addMethod.
  ///
  /// In en, this message translates to:
  /// **'Add method'**
  String get addMethod;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @saveShort.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveShort;

  /// No description provided for @methodHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Paytm, SBI, Amazon Pay...'**
  String get methodHint;

  /// No description provided for @categoryAddHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Groceries, Gym, OTT...'**
  String get categoryAddHint;

  /// No description provided for @deleteMethodTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete payment method?'**
  String get deleteMethodTitle;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get deleteCategoryTitle;

  /// No description provided for @deleteMethodBody.
  ///
  /// In en, this message translates to:
  /// **'This will remove \"{name}\" from your payment methods.'**
  String deleteMethodBody(String name);

  /// No description provided for @deleteCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'This will remove \"{name}\" from your categories.'**
  String deleteCategoryBody(String name);

  /// No description provided for @cannotDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete'**
  String get cannotDeleteTitle;

  /// No description provided for @cannotDeleteMethod.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete \"{name}\". At least one payment method is required.'**
  String cannotDeleteMethod(String name);

  /// No description provided for @cannotDeleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete \"{name}\". At least one category is required.'**
  String cannotDeleteCategory(String name);

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
