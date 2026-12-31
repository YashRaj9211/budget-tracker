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
  /// **'Dekh Kar'**
  String get appTitle;

  /// No description provided for @brandName.
  ///
  /// In en, this message translates to:
  /// **'Dekh Kar'**
  String get brandName;

  /// No description provided for @brandTagline.
  ///
  /// In en, this message translates to:
  /// **'budget • track • split'**
  String get brandTagline;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Track what you spend.\nSplit what you share'**
  String get welcomeTitle;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Your daily budget and the bills you share with friends, in one place'**
  String get welcomeDescription;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @haveAccountLink.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccountLink;

  /// No description provided for @authLoadingSignIn.
  ///
  /// In en, this message translates to:
  /// **'Signing you in'**
  String get authLoadingSignIn;

  /// No description provided for @authLoadingSetup.
  ///
  /// In en, this message translates to:
  /// **'Setting up your account'**
  String get authLoadingSetup;

  /// No description provided for @authLoadingHint.
  ///
  /// In en, this message translates to:
  /// **'This takes a few seconds'**
  String get authLoadingHint;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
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

  /// No description provided for @usernameChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get usernameChecking;

  /// No description provided for @usernameAvailable.
  ///
  /// In en, this message translates to:
  /// **'@{username} is free'**
  String usernameAvailable(String username);

  /// No description provided for @usernameUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That username is taken'**
  String get usernameUnavailable;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get processing;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get resendCode;

  /// No description provided for @resendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Send again in {seconds}s'**
  String resendCodeIn(int seconds);

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get noAccountPrompt;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @verificationCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit verification code'**
  String get verificationCodeLabel;

  /// No description provided for @errorNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get errorNameRequired;

  /// No description provided for @errorUsernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a username'**
  String get errorUsernameRequired;

  /// No description provided for @errorUsernameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Usernames need 3 to 20 letters, numbers or underscores'**
  String get errorUsernameInvalid;

  /// No description provided for @errorEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get errorEmailRequired;

  /// No description provided for @errorPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get errorPasswordRequired;

  /// No description provided for @errorPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters'**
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

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccountSection;

  /// No description provided for @profileManageSection.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get profileManageSection;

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

  /// No description provided for @shortcutSplitLabel.
  ///
  /// In en, this message translates to:
  /// **'Split expenses'**
  String get shortcutSplitLabel;

  /// No description provided for @shortcutFriendsLabel.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get shortcutFriendsLabel;

  /// No description provided for @shortcutAnalyticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get shortcutAnalyticsLabel;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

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

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @logOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logOutQuestion;

  /// No description provided for @logOutBody.
  ///
  /// In en, this message translates to:
  /// **'This clears your data from this device. Everything already synced stays in your account.'**
  String get logOutBody;

  /// No description provided for @logOutUnsynced.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change hasn\'t synced yet and will be lost.} other{{count} changes haven\'t synced yet and will be lost.}}'**
  String logOutUnsynced(int count);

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

  /// No description provided for @countShareInBudget.
  ///
  /// In en, this message translates to:
  /// **'Count my share ({amount}) in budget'**
  String countShareInBudget(String amount);

  /// No description provided for @countShareHint.
  ///
  /// In en, this message translates to:
  /// **'Only changes your budget. It stays in your total spending.'**
  String get countShareHint;

  /// No description provided for @lentNotSpending.
  ///
  /// In en, this message translates to:
  /// **'The {amount} you lend is never counted as spending.'**
  String lentNotSpending(String amount);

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
  /// **'Expense details'**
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
  /// **'Added at'**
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
  /// **'Total budget limit (₹)'**
  String get totalLimit;

  /// No description provided for @budgetSummaryDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String budgetSummaryDays(int count);

  /// No description provided for @budgetOverlapWarning.
  ///
  /// In en, this message translates to:
  /// **'This overlaps another budget. Home shows only one at a time.'**
  String get budgetOverlapWarning;

  /// No description provided for @saveBudget.
  ///
  /// In en, this message translates to:
  /// **'Save budget target'**
  String get saveBudget;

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
  /// **'Create your first spending ceiling above to track daily allowances and receive threshold warnings.'**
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

  /// No description provided for @groupSettledUp.
  ///
  /// In en, this message translates to:
  /// **'Settled up'**
  String get groupSettledUp;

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
  /// **'e.g. Goa Trip 🏖️, Roommates 🏠'**
  String get groupNameHint;

  /// No description provided for @groupDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get groupDescriptionLabel;

  /// No description provided for @groupDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Shared expenses for our trip'**
  String get groupDescriptionHint;

  /// No description provided for @groupColorTheme.
  ///
  /// In en, this message translates to:
  /// **'Color theme'**
  String get groupColorTheme;

  /// No description provided for @groupColorMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get groupColorMint;

  /// No description provided for @groupColorLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get groupColorLavender;

  /// No description provided for @groupColorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get groupColorPink;

  /// No description provided for @groupColorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get groupColorBlue;

  /// No description provided for @groupColorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get groupColorYellow;

  /// No description provided for @groupNoFriends.
  ///
  /// In en, this message translates to:
  /// **'You have no friends yet. Add some on the Friends tab.'**
  String get groupNoFriends;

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

  /// No description provided for @groupOptions.
  ///
  /// In en, this message translates to:
  /// **'Group options'**
  String get groupOptions;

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

  /// No description provided for @settleUp.
  ///
  /// In en, this message translates to:
  /// **'Settle Up'**
  String get settleUp;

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

  /// No description provided for @noGroupExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses in this group yet'**
  String get noGroupExpenses;

  /// No description provided for @groupNotFound.
  ///
  /// In en, this message translates to:
  /// **'This group no longer exists'**
  String get groupNotFound;

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPayment;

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
  /// **'Settle now'**
  String get settleMyShare;

  /// No description provided for @markAsReceived.
  ///
  /// In en, this message translates to:
  /// **'Mark as received'**
  String get markAsReceived;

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
  /// **'You are over budget by {amount}.'**
  String insightBudgetOver(String amount);

  /// No description provided for @insightBudgetOffPace.
  ///
  /// In en, this message translates to:
  /// **'At this pace you will spend about {projected} — {over} over your budget. Try to stay under {safe} a day.'**
  String insightBudgetOffPace(String projected, String over, String safe);

  /// No description provided for @insightBudgetOnTrack.
  ///
  /// In en, this message translates to:
  /// **'You are on track. You can spend about {safe} a day and stay within budget.'**
  String insightBudgetOnTrack(String safe);

  /// No description provided for @chartCategories.
  ///
  /// In en, this message translates to:
  /// **'Where the money went'**
  String get chartCategories;

  /// No description provided for @chartCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Share of this month\'s spending'**
  String get chartCategoriesHint;

  /// No description provided for @chartVersusLastHint.
  ///
  /// In en, this message translates to:
  /// **'Which categories went up or down'**
  String get chartVersusLastHint;

  /// No description provided for @chartSixMonths.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get chartSixMonths;

  /// No description provided for @chartSixMonthsHint.
  ///
  /// In en, this message translates to:
  /// **'Income, expenses and what you kept'**
  String get chartSixMonthsHint;

  /// No description provided for @legendIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get legendIncome;

  /// No description provided for @chartDaily.
  ///
  /// In en, this message translates to:
  /// **'Day by day'**
  String get chartDaily;

  /// No description provided for @chartDailyHint.
  ///
  /// In en, this message translates to:
  /// **'Bars = spent that day, line = running total'**
  String get chartDailyHint;

  /// No description provided for @chartWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Which days cost most'**
  String get chartWeekdays;

  /// No description provided for @chartWeekdaysHint.
  ///
  /// In en, this message translates to:
  /// **'Average spending by weekday (highest is highlighted)'**
  String get chartWeekdaysHint;

  /// No description provided for @budgetNone.
  ///
  /// In en, this message translates to:
  /// **'No active budget'**
  String get budgetNone;

  /// No description provided for @budgetNoneHint.
  ///
  /// In en, this message translates to:
  /// **'Create a budget with a date range to see how your spending compares.'**
  String get budgetNoneHint;

  /// No description provided for @budgetLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get budgetLeft;

  /// No description provided for @budgetSafePerDay.
  ///
  /// In en, this message translates to:
  /// **'Safe / day'**
  String get budgetSafePerDay;

  /// No description provided for @budgetDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'Days left'**
  String get budgetDaysLeft;

  /// No description provided for @budgetBurn.
  ///
  /// In en, this message translates to:
  /// **'Budget burn-down'**
  String get budgetBurn;

  /// No description provided for @budgetBurnHint.
  ///
  /// In en, this message translates to:
  /// **'Stay under the dotted line to be on an even pace'**
  String get budgetBurnHint;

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

  /// No description provided for @historyMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly spending'**
  String get historyMonthly;

  /// No description provided for @historyMonthlyHint.
  ///
  /// In en, this message translates to:
  /// **'Paid for yourself + your share of split bills'**
  String get historyMonthlyHint;

  /// No description provided for @historyByCategory.
  ///
  /// In en, this message translates to:
  /// **'By category'**
  String get historyByCategory;

  /// No description provided for @historyGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get historyGroups;

  /// No description provided for @historyGroupsHint.
  ///
  /// In en, this message translates to:
  /// **'Your share vs what the group spent'**
  String get historyGroupsHint;

  /// No description provided for @legendPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get legendPersonal;

  /// No description provided for @legendShared.
  ///
  /// In en, this message translates to:
  /// **'My share of splits'**
  String get legendShared;

  /// No description provided for @legendLent.
  ///
  /// In en, this message translates to:
  /// **'Paid for others'**
  String get legendLent;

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

  /// No description provided for @openMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get openMenu;

  /// No description provided for @closeMenu.
  ///
  /// In en, this message translates to:
  /// **'Close menu'**
  String get closeMenu;

  /// No description provided for @splitSharedBy.
  ///
  /// In en, this message translates to:
  /// **'Shared by'**
  String get splitSharedBy;

  /// No description provided for @splitChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get splitChange;

  /// No description provided for @splitDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get splitDone;

  /// No description provided for @splitFindPerson.
  ///
  /// In en, this message translates to:
  /// **'Find a person'**
  String get splitFindPerson;

  /// No description provided for @splitGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get splitGroupLabel;

  /// No description provided for @splitSelectGroup.
  ///
  /// In en, this message translates to:
  /// **'Select a group...'**
  String get splitSelectGroup;

  /// No description provided for @splitChooseGroup.
  ///
  /// In en, this message translates to:
  /// **'Choose a group'**
  String get splitChooseGroup;

  /// No description provided for @splitNoOneYet.
  ///
  /// In en, this message translates to:
  /// **'No one to show yet.'**
  String get splitNoOneYet;

  /// No description provided for @splitNoMembersNote.
  ///
  /// In en, this message translates to:
  /// **'No members selected — will be added as a group expense without splits.'**
  String get splitNoMembersNote;

  /// No description provided for @splitHintEqual.
  ///
  /// In en, this message translates to:
  /// **'Everyone pays the same'**
  String get splitHintEqual;

  /// No description provided for @splitHintExact.
  ///
  /// In en, this message translates to:
  /// **'Type what each person owes. The last one is filled in for you.'**
  String get splitHintExact;

  /// No description provided for @splitHintPercent.
  ///
  /// In en, this message translates to:
  /// **'Must add up to 100%. The last one is filled in for you.'**
  String get splitHintPercent;

  /// No description provided for @splitHintShares.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2 shares vs 1 share'**
  String get splitHintShares;

  /// No description provided for @splitPaidByYou.
  ///
  /// In en, this message translates to:
  /// **'Paid by you'**
  String get splitPaidByYou;

  /// No description provided for @splitPaidByName.
  ///
  /// In en, this message translates to:
  /// **'Paid by {name}'**
  String splitPaidByName(String name);

  /// No description provided for @splitNotSplit.
  ///
  /// In en, this message translates to:
  /// **'not split'**
  String get splitNotSplit;

  /// No description provided for @splitByEqual.
  ///
  /// In en, this message translates to:
  /// **'split equally'**
  String get splitByEqual;

  /// No description provided for @splitByExact.
  ///
  /// In en, this message translates to:
  /// **'split by amounts'**
  String get splitByExact;

  /// No description provided for @splitByPercent.
  ///
  /// In en, this message translates to:
  /// **'split by percent'**
  String get splitByPercent;

  /// No description provided for @splitByShares.
  ///
  /// In en, this message translates to:
  /// **'split by shares'**
  String get splitByShares;

  /// No description provided for @splitOnePerson.
  ///
  /// In en, this message translates to:
  /// **'1 person'**
  String get splitOnePerson;

  /// No description provided for @splitPeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} people'**
  String splitPeopleCount(int count);

  /// No description provided for @splitTwoNames.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String splitTwoNames(String first, String second);

  /// No description provided for @splitManyNames.
  ///
  /// In en, this message translates to:
  /// **'{first}, {second} and {count} more'**
  String splitManyNames(String first, String second, int count);

  /// No description provided for @splitEachShare.
  ///
  /// In en, this message translates to:
  /// **'{amount} each'**
  String splitEachShare(String amount);

  /// No description provided for @splitSelectPerson.
  ///
  /// In en, this message translates to:
  /// **'Select person...'**
  String get splitSelectPerson;

  /// No description provided for @confirmAmount.
  ///
  /// In en, this message translates to:
  /// **'Confirm {amount}'**
  String confirmAmount(String amount);

  /// No description provided for @shareReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get shareReceived;

  /// No description provided for @splitExpensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Split expenses'**
  String get splitExpensesTitle;

  /// No description provided for @yourGroups.
  ///
  /// In en, this message translates to:
  /// **'Your groups'**
  String get yourGroups;

  /// No description provided for @loadingGroups.
  ///
  /// In en, this message translates to:
  /// **'Loading split groups…'**
  String get loadingGroups;

  /// No description provided for @noGroupsBody.
  ///
  /// In en, this message translates to:
  /// **'Create a group with friends, roommates, or trip mates to split bills effortlessly.'**
  String get noGroupsBody;

  /// No description provided for @totalSpentLabel.
  ///
  /// In en, this message translates to:
  /// **'Total spent'**
  String get totalSpentLabel;

  /// No description provided for @owedToYouLabel.
  ///
  /// In en, this message translates to:
  /// **'Owed to you'**
  String get owedToYouLabel;

  /// No description provided for @youOweLabel.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOweLabel;

  /// No description provided for @balancesAndSettlement.
  ///
  /// In en, this message translates to:
  /// **'Member Balances & Settlement'**
  String get balancesAndSettlement;

  /// No description provided for @groupExpensesCount.
  ///
  /// In en, this message translates to:
  /// **'Group Expenses ({count})'**
  String groupExpensesCount(int count);

  /// No description provided for @addMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Add members to group'**
  String get addMembersTitle;

  /// No description provided for @addMembersSelect.
  ///
  /// In en, this message translates to:
  /// **'Select friends to add'**
  String get addMembersSelect;

  /// No description provided for @addMembersNone.
  ///
  /// In en, this message translates to:
  /// **'No more friends available to add.'**
  String get addMembersNone;

  /// No description provided for @addMembersButton.
  ///
  /// In en, this message translates to:
  /// **'Add members'**
  String get addMembersButton;

  /// No description provided for @groupMembersCount.
  ///
  /// In en, this message translates to:
  /// **'Add members ({count})'**
  String groupMembersCount(int count);

  /// No description provided for @creatorYou.
  ///
  /// In en, this message translates to:
  /// **'You (Creator)'**
  String get creatorYou;

  /// No description provided for @alwaysIncluded.
  ///
  /// In en, this message translates to:
  /// **'Always included'**
  String get alwaysIncluded;

  /// No description provided for @deleteExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete expense?'**
  String get deleteExpenseTitle;

  /// No description provided for @expenseToDelete.
  ///
  /// In en, this message translates to:
  /// **'Expense to delete'**
  String get expenseToDelete;

  /// No description provided for @deleteExpenseWarning.
  ///
  /// In en, this message translates to:
  /// **'This action is permanent and will recalculate balances for everyone in {group}.'**
  String deleteExpenseWarning(String group);

  /// No description provided for @deleteExpenseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, Delete Expense'**
  String get deleteExpenseConfirm;

  /// No description provided for @settlementBadge.
  ///
  /// In en, this message translates to:
  /// **'Settlement'**
  String get settlementBadge;

  /// No description provided for @settlePayer.
  ///
  /// In en, this message translates to:
  /// **'Payer'**
  String get settlePayer;

  /// No description provided for @settleRecipient.
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get settleRecipient;

  /// No description provided for @settleEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter amount'**
  String get settleEnterAmount;

  /// No description provided for @settlePresets.
  ///
  /// In en, this message translates to:
  /// **'Quick presets'**
  String get settlePresets;

  /// No description provided for @recordSettlementTitle.
  ///
  /// In en, this message translates to:
  /// **'Record settlement'**
  String get recordSettlementTitle;

  /// No description provided for @captionYouPaid.
  ///
  /// In en, this message translates to:
  /// **'you paid'**
  String get captionYouPaid;

  /// No description provided for @captionNotSplit.
  ///
  /// In en, this message translates to:
  /// **'not split'**
  String get captionNotSplit;

  /// No description provided for @captionYouReceived.
  ///
  /// In en, this message translates to:
  /// **'you received'**
  String get captionYouReceived;

  /// No description provided for @captionPayment.
  ///
  /// In en, this message translates to:
  /// **'payment'**
  String get captionPayment;

  /// No description provided for @captionYouLent.
  ///
  /// In en, this message translates to:
  /// **'you lent'**
  String get captionYouLent;

  /// No description provided for @captionAllSettled.
  ///
  /// In en, this message translates to:
  /// **'all settled'**
  String get captionAllSettled;

  /// No description provided for @captionSettled.
  ///
  /// In en, this message translates to:
  /// **'settled'**
  String get captionSettled;

  /// No description provided for @captionYouOwe.
  ///
  /// In en, this message translates to:
  /// **'you owe'**
  String get captionYouOwe;

  /// No description provided for @captionNotInvolved.
  ///
  /// In en, this message translates to:
  /// **'not involved'**
  String get captionNotInvolved;

  /// No description provided for @simplifyHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How simplify debts works'**
  String get simplifyHowTitle;

  /// No description provided for @simplifyCurrently.
  ///
  /// In en, this message translates to:
  /// **'Currently {state}.'**
  String simplifyCurrently(String state);

  /// No description provided for @stateOn.
  ///
  /// In en, this message translates to:
  /// **'on'**
  String get stateOn;

  /// No description provided for @stateOff.
  ///
  /// In en, this message translates to:
  /// **'off'**
  String get stateOff;

  /// No description provided for @confirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmLabel;

  /// No description provided for @deleteExpenseAction.
  ///
  /// In en, this message translates to:
  /// **'Delete split expense'**
  String get deleteExpenseAction;

  /// No description provided for @viewDetailsAction.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetailsAction;

  /// No description provided for @debtsOwesYouLine.
  ///
  /// In en, this message translates to:
  /// **'{name} owes you'**
  String debtsOwesYouLine(String name);

  /// No description provided for @debtsYouOweLine.
  ///
  /// In en, this message translates to:
  /// **'You owe {name}'**
  String debtsYouOweLine(String name);

  /// No description provided for @debtsOwesLine.
  ///
  /// In en, this message translates to:
  /// **'{from} owes {to}'**
  String debtsOwesLine(String from, String to);

  /// No description provided for @simplifyOnLabel.
  ///
  /// In en, this message translates to:
  /// **'On:'**
  String get simplifyOnLabel;

  /// No description provided for @simplifyOffLabel.
  ///
  /// In en, this message translates to:
  /// **'Off:'**
  String get simplifyOffLabel;

  /// No description provided for @groupMembersTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} Members'**
  String groupMembersTotal(int count);

  /// No description provided for @paidAmountSuffix.
  ///
  /// In en, this message translates to:
  /// **'paid {amount}'**
  String paidAmountSuffix(String amount);

  /// No description provided for @sourceDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get sourceDevice;

  /// No description provided for @sourceAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get sourceAccount;

  /// No description provided for @chartNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet'**
  String get chartNothingYet;

  /// No description provided for @chartOthers.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get chartOthers;

  /// No description provided for @chartNoExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month'**
  String get chartNoExpenses;

  /// No description provided for @chartMonthVsMonth.
  ///
  /// In en, this message translates to:
  /// **'{current} vs {previous}'**
  String chartMonthVsMonth(String current, String previous);

  /// No description provided for @chartCompareEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add expenses to compare months'**
  String get chartCompareEmpty;

  /// No description provided for @chartAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get chartAccounts;

  /// No description provided for @chartAccountsHint.
  ///
  /// In en, this message translates to:
  /// **'Money in and out of each account'**
  String get chartAccountsHint;

  /// No description provided for @chartNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions this month'**
  String get chartNoTransactions;

  /// No description provided for @legendIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get legendIn;

  /// No description provided for @legendOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get legendOut;

  /// No description provided for @legendExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get legendExpenses;

  /// No description provided for @legendSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get legendSavings;

  /// No description provided for @chartNotEnoughHistory.
  ///
  /// In en, this message translates to:
  /// **'Not enough history yet'**
  String get chartNotEnoughHistory;

  /// No description provided for @chartSavingsRateCaption.
  ///
  /// In en, this message translates to:
  /// **'Share of income saved each month'**
  String get chartSavingsRateCaption;

  /// No description provided for @legendSpentThatDay.
  ///
  /// In en, this message translates to:
  /// **'Spent that day'**
  String get legendSpentThatDay;

  /// No description provided for @legendRunningTotal.
  ///
  /// In en, this message translates to:
  /// **'Running total'**
  String get legendRunningTotal;

  /// No description provided for @chartDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String chartDayTitle(String day);

  /// No description provided for @legendAveragePerDay.
  ///
  /// In en, this message translates to:
  /// **'Average per day'**
  String get legendAveragePerDay;

  /// No description provided for @chartEvenPace.
  ///
  /// In en, this message translates to:
  /// **'Even pace'**
  String get chartEvenPace;

  /// No description provided for @chartYouSpent.
  ///
  /// In en, this message translates to:
  /// **'You spent'**
  String get chartYouSpent;

  /// No description provided for @chartLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit'**
  String get chartLimit;

  /// No description provided for @versusLastMonth.
  ///
  /// In en, this message translates to:
  /// **'vs last month'**
  String get versusLastMonth;

  /// No description provided for @changeNewLastMonth.
  ///
  /// In en, this message translates to:
  /// **'New · no data for last month'**
  String get changeNewLastMonth;

  /// No description provided for @changeNewFor.
  ///
  /// In en, this message translates to:
  /// **'New · no data for {month}'**
  String changeNewFor(String month);

  /// No description provided for @changeNone.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get changeNone;

  /// No description provided for @changeHigher.
  ///
  /// In en, this message translates to:
  /// **'{percent}% higher'**
  String changeHigher(String percent);

  /// No description provided for @changeLower.
  ///
  /// In en, this message translates to:
  /// **'{percent}% lower'**
  String changeLower(String percent);

  /// No description provided for @percentOfIncome.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of income'**
  String percentOfIncome(String percent);

  /// No description provided for @noIncomeYet.
  ///
  /// In en, this message translates to:
  /// **'No income yet'**
  String get noIncomeYet;

  /// No description provided for @yourBudget.
  ///
  /// In en, this message translates to:
  /// **'Your budget'**
  String get yourBudget;

  /// No description provided for @budgetOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get budgetOnTrack;

  /// No description provided for @budgetOverBudget.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get budgetOverBudget;

  /// No description provided for @budgetWatchOut.
  ///
  /// In en, this message translates to:
  /// **'Watch out'**
  String get budgetWatchOut;

  /// No description provided for @budgetOfLimit.
  ///
  /// In en, this message translates to:
  /// **'of {limit}'**
  String budgetOfLimit(String limit);

  /// No description provided for @budgetUsedRange.
  ///
  /// In en, this message translates to:
  /// **'{percent}% used · {start} to {end}'**
  String budgetUsedRange(String percent, String start, String end);

  /// No description provided for @budgetOverBy.
  ///
  /// In en, this message translates to:
  /// **'Over by'**
  String get budgetOverBy;

  /// No description provided for @budgetPaceBefore.
  ///
  /// In en, this message translates to:
  /// **'At your current pace you will spend about '**
  String get budgetPaceBefore;

  /// No description provided for @budgetPaceAfter.
  ///
  /// In en, this message translates to:
  /// **' by {date}.'**
  String budgetPaceAfter(String date);

  /// No description provided for @accountAnalyticsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your account analytics. Check your connection and try again.'**
  String get accountAnalyticsError;

  /// No description provided for @loadingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingEllipsis;

  /// No description provided for @spentInMonths.
  ///
  /// In en, this message translates to:
  /// **'Spent in {months} months'**
  String spentInMonths(String months);

  /// No description provided for @accountNoSpending.
  ///
  /// In en, this message translates to:
  /// **'No spending in this period'**
  String get accountNoSpending;

  /// No description provided for @accountNoCategories.
  ///
  /// In en, this message translates to:
  /// **'No categorised spending yet'**
  String get accountNoCategories;

  /// No description provided for @accountNoGroups.
  ///
  /// In en, this message translates to:
  /// **'No group spending yet'**
  String get accountNoGroups;

  /// No description provided for @legendGroupTotal.
  ///
  /// In en, this message translates to:
  /// **'Group total'**
  String get legendGroupTotal;

  /// No description provided for @legendMyShare.
  ///
  /// In en, this message translates to:
  /// **'My share'**
  String get legendMyShare;

  /// No description provided for @rangeMonths.
  ///
  /// In en, this message translates to:
  /// **'{months} months'**
  String rangeMonths(String months);

  /// No description provided for @statusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get statusProcessing;

  /// No description provided for @statusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success!'**
  String get statusSuccess;

  /// No description provided for @statusNiceOne.
  ///
  /// In en, this message translates to:
  /// **'Nice one!'**
  String get statusNiceOne;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @statusGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get statusGotIt;

  /// No description provided for @friendsSendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Sending invite...'**
  String get friendsSendingTitle;

  /// No description provided for @friendsSendingMessage.
  ///
  /// In en, this message translates to:
  /// **'Sending friend request to {name}'**
  String friendsSendingMessage(String name);

  /// No description provided for @friendsInviteSent.
  ///
  /// In en, this message translates to:
  /// **'Invite sent!'**
  String get friendsInviteSent;

  /// No description provided for @friendsConnectingTitle.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get friendsConnectingTitle;

  /// No description provided for @friendsConnectingMessage.
  ///
  /// In en, this message translates to:
  /// **'Connecting with {name}'**
  String friendsConnectingMessage(String name);

  /// No description provided for @friendsConnectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Connected!'**
  String get friendsConnectedTitle;

  /// No description provided for @friendFallbackName.
  ///
  /// In en, this message translates to:
  /// **'friend'**
  String get friendFallbackName;

  /// No description provided for @groupCreatingMessage.
  ///
  /// In en, this message translates to:
  /// **'Setting up split group \"{name}\"'**
  String groupCreatingMessage(String name);

  /// No description provided for @groupCreatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Group \"{name}\" created successfully'**
  String groupCreatedMessage(String name);

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @settleProcessingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your settlement transfer is processing'**
  String get settleProcessingMessage;

  /// No description provided for @settleSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'{amount} settlement to {name} was successful'**
  String settleSuccessMessage(String amount, String name);

  /// No description provided for @membersAddingTitle.
  ///
  /// In en, this message translates to:
  /// **'Adding Members...'**
  String get membersAddingTitle;

  /// No description provided for @membersAddingMessage.
  ///
  /// In en, this message translates to:
  /// **'Adding selected friends to \"{name}\"'**
  String membersAddingMessage(String name);

  /// No description provided for @membersAddedMessage.
  ///
  /// In en, this message translates to:
  /// **'Members added to \"{name}\" successfully'**
  String membersAddedMessage(String name);

  /// No description provided for @expenseDeletingTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleting expense...'**
  String get expenseDeletingTitle;

  /// No description provided for @expenseDeletingMessage.
  ///
  /// In en, this message translates to:
  /// **'Removing expense from group'**
  String get expenseDeletingMessage;

  /// No description provided for @expenseDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted'**
  String get expenseDeletedTitle;

  /// No description provided for @expenseDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'The group expense has been deleted'**
  String get expenseDeletedMessage;

  /// No description provided for @simplifyErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not update'**
  String get simplifyErrorTitle;

  /// No description provided for @simplifyErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again'**
  String get simplifyErrorMessage;

  /// No description provided for @emailNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get emailNone;

  /// No description provided for @budgetSavedBang.
  ///
  /// In en, this message translates to:
  /// **'Saved!'**
  String get budgetSavedBang;

  /// No description provided for @alertThresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'Alert threshold (%)'**
  String get alertThresholdLabel;

  /// No description provided for @threshold50.
  ///
  /// In en, this message translates to:
  /// **'50% used (Early warning)'**
  String get threshold50;

  /// No description provided for @threshold75.
  ///
  /// In en, this message translates to:
  /// **'75% used'**
  String get threshold75;

  /// No description provided for @threshold80.
  ///
  /// In en, this message translates to:
  /// **'80% used (Recommended)'**
  String get threshold80;

  /// No description provided for @threshold90.
  ///
  /// In en, this message translates to:
  /// **'90% used (Late alert)'**
  String get threshold90;

  /// No description provided for @threshold100.
  ///
  /// In en, this message translates to:
  /// **'100% used (Hard limit)'**
  String get threshold100;

  /// No description provided for @budgetPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Budget period'**
  String get budgetPeriodLabel;

  /// No description provided for @dailyAllowanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily allowance'**
  String get dailyAllowanceLabel;

  /// No description provided for @budgetPerDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} / day'**
  String budgetPerDay(String amount);

  /// No description provided for @alertTriggersAt.
  ///
  /// In en, this message translates to:
  /// **'Alert triggers at'**
  String get alertTriggersAt;

  /// No description provided for @alertTriggerValue.
  ///
  /// In en, this message translates to:
  /// **'{amount} ({percent}%)'**
  String alertTriggerValue(String amount, int percent);

  /// No description provided for @budgetSavingTitle.
  ///
  /// In en, this message translates to:
  /// **'Saving budget target...'**
  String get budgetSavingTitle;

  /// No description provided for @budgetSavingMessage.
  ///
  /// In en, this message translates to:
  /// **'Allocating {amount} for {days} days'**
  String budgetSavingMessage(String amount, int days);

  /// No description provided for @budgetSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget saved!'**
  String get budgetSavedTitle;

  /// No description provided for @budgetSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Budget set for {start} → {end}'**
  String budgetSavedMessage(String start, String end);

  /// No description provided for @savedBudgetsHint.
  ///
  /// In en, this message translates to:
  /// **'Active, upcoming, and archived periods'**
  String get savedBudgetsHint;

  /// No description provided for @budgetRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String budgetRange(String start, String end);

  /// No description provided for @alertAtPercent.
  ///
  /// In en, this message translates to:
  /// **'Alert at {percent}%'**
  String alertAtPercent(int percent);

  /// No description provided for @budgetPerDayShort.
  ///
  /// In en, this message translates to:
  /// **'{amount}/day'**
  String budgetPerDayShort(String amount);

  /// No description provided for @budgetDeletePrompt.
  ///
  /// In en, this message translates to:
  /// **'Delete?'**
  String get budgetDeletePrompt;

  /// No description provided for @confirmDeleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm delete'**
  String get confirmDeleteLabel;

  /// No description provided for @budgetDeletingTitle.
  ///
  /// In en, this message translates to:
  /// **'Deleting budget...'**
  String get budgetDeletingTitle;

  /// No description provided for @budgetDeletingMessage.
  ///
  /// In en, this message translates to:
  /// **'Removing budget cycle'**
  String get budgetDeletingMessage;

  /// No description provided for @budgetRemovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget removed'**
  String get budgetRemovedTitle;

  /// No description provided for @budgetRemovedMessage.
  ///
  /// In en, this message translates to:
  /// **'The budget period has been deleted'**
  String get budgetRemovedMessage;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesHint.
  ///
  /// In en, this message translates to:
  /// **'For classifying your expenses'**
  String get categoriesHint;

  /// No description provided for @paymentMethodsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment methods'**
  String get paymentMethodsTitle;

  /// No description provided for @paymentMethodsHint.
  ///
  /// In en, this message translates to:
  /// **'Accounts or cards used'**
  String get paymentMethodsHint;

  /// No description provided for @deleteNamed.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String deleteNamed(String name);

  /// No description provided for @detailAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get detailAccount;

  /// No description provided for @detailSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get detailSync;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncPending;

  /// No description provided for @syncDone.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncDone;

  /// No description provided for @settlingTitle.
  ///
  /// In en, this message translates to:
  /// **'Settling...'**
  String get settlingTitle;

  /// No description provided for @settlingMine.
  ///
  /// In en, this message translates to:
  /// **'Marking your share as settled'**
  String get settlingMine;

  /// No description provided for @settlingOther.
  ///
  /// In en, this message translates to:
  /// **'Marking {name}\'s share as settled'**
  String settlingOther(String name);

  /// No description provided for @settledTitle.
  ///
  /// In en, this message translates to:
  /// **'Settled!'**
  String get settledTitle;

  /// No description provided for @settledMessage.
  ///
  /// In en, this message translates to:
  /// **'{amount} marked as settled for this expense'**
  String settledMessage(String amount);

  /// No description provided for @introGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get introGetStarted;

  /// No description provided for @introSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get introSkip;

  /// No description provided for @introStepOf.
  ///
  /// In en, this message translates to:
  /// **'{step} of {total}'**
  String introStepOf(int step, int total);

  /// No description provided for @introBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'What can you spend in the next 30 days?'**
  String get introBudgetTitle;

  /// No description provided for @introBudgetBody.
  ///
  /// In en, this message translates to:
  /// **'Drag, or tap the amount to type it.'**
  String get introBudgetBody;

  /// No description provided for @introAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Budget for the next 30 days, in rupees'**
  String get introAmountLabel;

  /// No description provided for @introPerDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} a day'**
  String introPerDay(String amount);

  /// No description provided for @introSetAmount.
  ///
  /// In en, this message translates to:
  /// **'Set {amount}'**
  String introSetAmount(String amount);

  /// No description provided for @introEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get introEnterAmount;

  /// No description provided for @introStackHint.
  ///
  /// In en, this message translates to:
  /// **'Budget for the next 30 days'**
  String get introStackHint;

  /// No description provided for @introSpendTitle.
  ///
  /// In en, this message translates to:
  /// **'Go on, buy something'**
  String get introSpendTitle;

  /// No description provided for @introSpendIdle.
  ///
  /// In en, this message translates to:
  /// **'This is practice, so nothing is saved.'**
  String get introSpendIdle;

  /// No description provided for @introSpendUnder.
  ///
  /// In en, this message translates to:
  /// **'Stop here and tomorrow gives you {amount}.'**
  String introSpendUnder(String amount);

  /// No description provided for @introSpendOver.
  ///
  /// In en, this message translates to:
  /// **'You went over, so tomorrow drops to {amount}.'**
  String introSpendOver(String amount);

  /// No description provided for @introSpendAll.
  ///
  /// In en, this message translates to:
  /// **'That is the whole budget. Nothing is left for the other 29 days.'**
  String get introSpendAll;

  /// No description provided for @introLeftToday.
  ///
  /// In en, this message translates to:
  /// **'Left for today'**
  String get introLeftToday;

  /// No description provided for @introOverToday.
  ///
  /// In en, this message translates to:
  /// **'Over for today'**
  String get introOverToday;

  /// No description provided for @introItemChai.
  ///
  /// In en, this message translates to:
  /// **'Chai'**
  String get introItemChai;

  /// No description provided for @introItemAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get introItemAuto;

  /// No description provided for @introItemLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get introItemLunch;

  /// No description provided for @introItemMovie.
  ///
  /// In en, this message translates to:
  /// **'Movie'**
  String get introItemMovie;

  /// No description provided for @introItemShoes.
  ///
  /// In en, this message translates to:
  /// **'Shoes'**
  String get introItemShoes;

  /// No description provided for @introSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Dinner was {amount}.\nWho joined you?'**
  String introSplitTitle(String amount);

  /// No description provided for @introSplitIdle.
  ///
  /// In en, this message translates to:
  /// **'You paid the bill. Tap the friends who ate with you.'**
  String get introSplitIdle;

  /// No description provided for @introOwesOne.
  ///
  /// In en, this message translates to:
  /// **'{first} owes you {amount}.'**
  String introOwesOne(String first, String amount);

  /// No description provided for @introOwesTwo.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second} each owe you {amount}.'**
  String introOwesTwo(String first, String second, String amount);

  /// No description provided for @introOwesThree.
  ///
  /// In en, this message translates to:
  /// **'{first}, {second} and {third} each owe you {amount}.'**
  String introOwesThree(
    String first,
    String second,
    String third,
    String amount,
  );

  /// No description provided for @introFriendMeera.
  ///
  /// In en, this message translates to:
  /// **'Meera'**
  String get introFriendMeera;

  /// No description provided for @introFriendKabir.
  ///
  /// In en, this message translates to:
  /// **'Kabir'**
  String get introFriendKabir;

  /// No description provided for @introFriendZoya.
  ///
  /// In en, this message translates to:
  /// **'Zoya'**
  String get introFriendZoya;

  /// No description provided for @introContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get introContinue;

  /// No description provided for @introReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your budget is ready'**
  String get introReadyTitle;

  /// No description provided for @introReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Create an account and this card will be on your home screen.'**
  String get introReadyBody;

  /// No description provided for @introChangeAmount.
  ///
  /// In en, this message translates to:
  /// **'Change the amount'**
  String get introChangeAmount;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an email like name@example.com'**
  String get errorEmailInvalid;

  /// No description provided for @signupNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get signupNameTitle;

  /// No description provided for @signupNameNote.
  ///
  /// In en, this message translates to:
  /// **'Friends see it on the bills you share.'**
  String get signupNameNote;

  /// No description provided for @usernameWillBe.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be @{username}'**
  String usernameWillBe(String username);

  /// No description provided for @signupEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your email?'**
  String get signupEmailTitle;

  /// No description provided for @signupEmailNote.
  ///
  /// In en, this message translates to:
  /// **'We send a 6-digit code to check it is yours.'**
  String get signupEmailNote;

  /// No description provided for @addPhone.
  ///
  /// In en, this message translates to:
  /// **'Add a phone number'**
  String get addPhone;

  /// No description provided for @phoneOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number (optional)'**
  String get phoneOptionalLabel;

  /// No description provided for @signupPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a password'**
  String get signupPasswordTitle;

  /// No description provided for @passwordAtLeast.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters.'**
  String passwordAtLeast(int count);

  /// No description provided for @passwordMoreToGo.
  ///
  /// In en, this message translates to:
  /// **'{count} more to go.'**
  String passwordMoreToGo(int count);

  /// No description provided for @passwordLongEnough.
  ///
  /// In en, this message translates to:
  /// **'That is long enough.'**
  String get passwordLongEnough;

  /// No description provided for @sendMyCode.
  ///
  /// In en, this message translates to:
  /// **'Send my code'**
  String get sendMyCode;

  /// No description provided for @signInInstead.
  ///
  /// In en, this message translates to:
  /// **'Sign in instead'**
  String get signInInstead;

  /// No description provided for @codeTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get codeTitle;

  /// No description provided for @codeNote.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 digits we sent to'**
  String get codeNote;

  /// No description provided for @codeNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet?'**
  String get codeNothingYet;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @loginByCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with a code'**
  String get loginByCodeTitle;

  /// No description provided for @loginByCodeNote.
  ///
  /// In en, this message translates to:
  /// **'We email you 6 digits, no password needed.'**
  String get loginByCodeNote;

  /// No description provided for @loginUseCode.
  ///
  /// In en, this message translates to:
  /// **'Email me a code instead'**
  String get loginUseCode;

  /// No description provided for @loginUsePassword.
  ///
  /// In en, this message translates to:
  /// **'Use my password'**
  String get loginUsePassword;

  /// No description provided for @createAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAnAccount;

  /// No description provided for @memberCardBudget.
  ///
  /// In en, this message translates to:
  /// **'{amount} for your first 30 days'**
  String memberCardBudget(String amount);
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
