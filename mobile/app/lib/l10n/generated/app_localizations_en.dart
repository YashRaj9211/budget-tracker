// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Divvit';

  @override
  String get brandName => 'divvit';

  @override
  String get brandTagline => 'budget • track • split';

  @override
  String get welcomeTitle => 'Smart Spending';

  @override
  String get welcomeDescription =>
      'Manage personal expenses, split bills effortlessly with friends, and stay stress-free.';

  @override
  String get createAccount => 'Create Account';

  @override
  String get signIn => 'Sign In';

  @override
  String get loginTitle => 'Welcome Back!';

  @override
  String get loginSubtitlePassword =>
      'Sign in to access your budget and split balances';

  @override
  String get loginSubtitleCode =>
      'Sign in password-free with a secure email code';

  @override
  String get loginCodeTitle => 'Enter Code';

  @override
  String loginCodeSubtitle(String email) {
    return 'Enter the 6-digit code sent to $email';
  }

  @override
  String get signupTitle => 'Welcome!';

  @override
  String get signupSubtitle =>
      'Create an account to join Divvit and manage expenses';

  @override
  String get signupCodeTitle => 'Verify Your Email';

  @override
  String signupCodeSubtitle(String email) {
    return 'Enter the 6-digit verification code sent to $email';
  }

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get fullNameHint => 'e.g. Yash Raj';

  @override
  String get usernameLabel => 'Username';

  @override
  String get usernameHint => 'yashraj';

  @override
  String get emailLabel => 'Email Address';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => '••••••••';

  @override
  String get phoneLabel => 'Phone Number';

  @override
  String get optionalLabel => '(optional)';

  @override
  String get phoneHint => '+91 98765 43210';

  @override
  String get usernameChecking => 'Checking availability...';

  @override
  String usernameAvailable(String username) {
    return '@$username is available';
  }

  @override
  String get usernameUnavailable => 'Username is not available';

  @override
  String get signInWithPasswordInstead => 'Sign in with password instead';

  @override
  String get forgotPasswordUseCode => 'Forgot password? Sign in with Email OTP';

  @override
  String get continueToVerification => 'Continue to Verification';

  @override
  String get verifyAndCreateAccount => 'Verify & Create Account';

  @override
  String get sendVerificationCode => 'Send Verification Code';

  @override
  String get verifyAndSignIn => 'Verify & Sign In';

  @override
  String get processing => 'Processing...';

  @override
  String get codeSentTo => 'Code sent to';

  @override
  String get changeDetails => 'Change details';

  @override
  String get changeEmail => 'Change email';

  @override
  String get resendCode => 'Resend Code';

  @override
  String resendCodeIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get noAccountPrompt => 'Don\'t have an account?';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String get goBack => 'Go back';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get verificationCodeLabel => '6-digit verification code';

  @override
  String get errorNameRequired => 'Please enter your full name';

  @override
  String get errorUsernameRequired => 'Please enter a username';

  @override
  String get errorUsernameInvalid =>
      'Username must be 3-20 characters: letters, numbers or underscore';

  @override
  String get errorEmailRequired => 'Please enter your email address';

  @override
  String get errorPasswordRequired => 'Please enter your password';

  @override
  String get errorPasswordTooShort => 'Password must be at least 6 characters';

  @override
  String get errorCodeIncomplete => 'Enter the 6-digit code';

  @override
  String get errorNetwork => 'Cannot reach the server. Check your connection.';

  @override
  String get errorTimeout =>
      'The server took too long to answer. Please try again.';

  @override
  String get errorServer => 'Something went wrong. Please try again.';

  @override
  String get errorSessionExpired =>
      'Your session has expired. Please log in again.';

  @override
  String get errorStorage => 'Could not read or save data on this device.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabSplit => 'Split';

  @override
  String get tabFriends => 'Friends';

  @override
  String get tabAnalytics => 'Analytics';

  @override
  String get tabProfile => 'Profile';

  @override
  String get screenNotBuiltYet => 'This screen is not built yet.';

  @override
  String get profileTitle => 'Profile & account';

  @override
  String get profileSubtitle => 'Manage your session and settings';

  @override
  String get activeSession => 'Active session';

  @override
  String userHandle(String username) {
    return '@$username';
  }

  @override
  String userHandleWithTag(String username, String tag) {
    return '@$username#$tag';
  }

  @override
  String get emailRowLabel => 'Email';

  @override
  String get phoneRowLabel => 'Phone';

  @override
  String get notProvided => 'Not provided';

  @override
  String get managementShortcuts => 'Management shortcuts';

  @override
  String get shortcutSplitLabel => 'Split expenses';

  @override
  String get shortcutSplitCaption => 'Groups & shared bills';

  @override
  String get shortcutFriendsLabel => 'Friends';

  @override
  String get shortcutFriendsCaption => 'Manage connections';

  @override
  String get shortcutAnalyticsLabel => 'Analytics';

  @override
  String get shortcutAnalyticsCaption => 'Trends & breakdown';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceSubtitle => 'Choose light, dark or follow your device';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get sessionSecurityTitle => 'Session security';

  @override
  String get sessionSecurityBody =>
      'Log out to disconnect active live synchronization and clear your local credentials on this device.';

  @override
  String get logOut => 'Log out';

  @override
  String get logOutQuestion => 'Are you sure you want to log out?';

  @override
  String get logOutConfirm => 'Yes, log out';

  @override
  String get cancel => 'Cancel';

  @override
  String get pageNotFoundTitle => 'Page not found';

  @override
  String get pageNotFoundBody => 'This page doesn\'t exist or has moved.';

  @override
  String get goHome => 'Go to Home';

  @override
  String get errorIdentifierRequired => 'Please enter an email or username';

  @override
  String get errorAmountInvalid => 'Enter an amount more than 0';

  @override
  String get errorBudgetDates => 'End date must be on or after start date.';

  @override
  String get errorBudgetLimit => 'Please enter a budget limit greater than 0.';

  @override
  String get noticeFriendRequestReceived =>
      'You have received a new friend request!';

  @override
  String get noticeFriendRequestAccepted => 'Your friend request was accepted!';

  @override
  String get offlineBanner => 'Offline · showing saved data';

  @override
  String pendingSyncCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting to sync',
      one: '1 change waiting to sync',
    );
    return '$_temp0';
  }

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get retry => 'Retry';

  @override
  String get close => 'Close';

  @override
  String get budgetTitle => 'Budget';

  @override
  String get budgetSettings => 'Budget settings';

  @override
  String dateRange(String start, String end) {
    return '$start → $end';
  }

  @override
  String get todaysAllowance => 'Today\'s allowance';

  @override
  String get underBudget => 'Under budget';

  @override
  String get overBudget => 'Over budget';

  @override
  String amountOfLimit(String spent, String limit) {
    return '$spent of $limit';
  }

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get budgetTapToFilter => 'Tap to see expenses in this budget';

  @override
  String get budgetTapToShowAll => 'Showing budget expenses · tap to show all';

  @override
  String get noActiveBudget => 'No active budget';

  @override
  String get noActiveBudgetBody =>
      'Set up a budget with a date range to track your spending.';

  @override
  String get createBudget => 'Create Budget';

  @override
  String get spentThisMonth => 'Spent this month';

  @override
  String versusMonth(String month) {
    return 'vs $month';
  }

  @override
  String sameAsMonth(String month) {
    return 'Same as $month';
  }

  @override
  String higherVersusMonth(String percent, String month) {
    return '$percent% higher vs $month';
  }

  @override
  String lowerVersusMonth(String percent, String month) {
    return '$percent% lower vs $month';
  }

  @override
  String categoryShare(String name, String percent) {
    return '$name $percent%';
  }

  @override
  String get spendingByCategory => 'Spending by category';

  @override
  String get spentSoFarChart => 'Running total of spending this month';

  @override
  String get analyticsLink => 'Analytics';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get budgetExpensesTitle => 'Budget expenses';

  @override
  String budgetExpensesSummary(String start, String end, String amount) {
    return '$start → $end · $amount spent';
  }

  @override
  String get showAll => 'Show all';

  @override
  String get couldNotLoadTransactions => 'Could not load transactions';

  @override
  String get noTransactionsThisMonth => 'No transactions this month';

  @override
  String get noBudgetExpenses => 'No expenses in this budget yet';

  @override
  String get addFirstExpenseHint => 'Tap + below to add your first expense';

  @override
  String get chipSplit => 'Split';

  @override
  String get chipNotInBudget => 'Not in budget';

  @override
  String get chipNotSynced => 'Not synced';

  @override
  String get chipSyncFailed => 'Not saved';

  @override
  String get chipChangedElsewhere => 'Changed elsewhere';

  @override
  String feedLent(String amount) {
    return 'Lent $amount';
  }

  @override
  String get feedYouOwe => 'You owe';

  @override
  String get feedSettled => 'Settled';

  @override
  String get feedNotSplit => 'Not split';

  @override
  String get addTransaction => 'Add transaction';

  @override
  String get viewGroup => 'View group in split';

  @override
  String get editTransaction => 'Edit transaction';

  @override
  String get deleteTransaction => 'Delete transaction';

  @override
  String get viewDetails => 'View details';

  @override
  String get deleteTransactionTitle => 'Delete transaction?';

  @override
  String get deleteTransactionBody => 'This removes it for everyone involved.';

  @override
  String get delete => 'Delete';

  @override
  String get transactionDeleted => 'Transaction deleted';

  @override
  String get errorUnexpected => 'Something went wrong. Please try again.';

  @override
  String get formAddTransaction => 'Add transaction';

  @override
  String get formEditTransaction => 'Edit transaction';

  @override
  String get typeExpense => 'Expense';

  @override
  String get typeIncome => 'Income';

  @override
  String get typeSplit => 'Split';

  @override
  String get amountLabel => 'Amount';

  @override
  String get amountHint => '0 (or 120+80)';

  @override
  String get descriptionLabel => 'What was it for?';

  @override
  String get optionalSuffix => '(optional)';

  @override
  String get descriptionHint => 'e.g. Chai tapri, Auto fare, Blinkit';

  @override
  String get dateLabel => 'Date';

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get datePick => 'Pick date';

  @override
  String get categoryLabel => 'Category';

  @override
  String get countInBudget => 'Count in budget';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get addExpenseButton => 'Add expense';

  @override
  String get addIncomeButton => 'Add income';

  @override
  String get operatorPlus => 'Add';

  @override
  String get operatorMinus => 'Subtract';

  @override
  String get operatorTimes => 'Multiply';

  @override
  String get operatorDivide => 'Divide';

  @override
  String get back => 'Back';

  @override
  String get detailsTitle => 'Transaction details';

  @override
  String get detailType => 'Type';

  @override
  String get detailCategory => 'Category';

  @override
  String get detailDate => 'Date';

  @override
  String get detailTimeAdded => 'Time added';

  @override
  String get detailCountsInBudget => 'Counts in budget';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get typePersonalLabel => 'Expense';

  @override
  String get transactionNotFound => 'This transaction no longer exists';

  @override
  String get edit => 'Edit';

  @override
  String get viewSplitDetails => 'Open split details';

  @override
  String get budgetSettingsTitle => 'Budget settings';

  @override
  String budgetCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cycles',
      one: '1 cycle',
    );
    return '$_temp0';
  }

  @override
  String get newBudgetTarget => 'New budget target';

  @override
  String get newBudgetSubtitle => 'Set spending limit for your chosen period';

  @override
  String get durationPresets => 'Duration presets';

  @override
  String get presetThisMonth => 'This month';

  @override
  String get presetNext30 => 'Next 30 days';

  @override
  String get presetNext14 => 'Next 14 days';

  @override
  String get presetNext7 => 'Next 7 days';

  @override
  String get startDate => 'Start date';

  @override
  String get endDate => 'End date';

  @override
  String get totalLimit => 'Total limit';

  @override
  String budgetSummaryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String budgetSummaryDaily(String amount) {
    return '$amount per day';
  }

  @override
  String get budgetOverlapWarning =>
      'This overlaps another budget. Home shows only one at a time.';

  @override
  String get saveBudget => 'Save budget';

  @override
  String get budgetSaved => 'Budget saved';

  @override
  String get savedBudgets => 'Saved budgets';

  @override
  String get noBudgetsYet => 'No budgets saved yet';

  @override
  String get noBudgetsBody =>
      'Create your first spending limit above to track daily allowances.';

  @override
  String get phaseActive => 'Active';

  @override
  String get phaseUpcoming => 'Upcoming';

  @override
  String get phasePast => 'Past';

  @override
  String budgetSpentOfLimit(String spent) {
    return '$spent spent';
  }

  @override
  String get deleteBudgetTitle => 'Delete budget?';

  @override
  String get deleteBudgetBody =>
      'The expenses stay; only this budget period is removed.';

  @override
  String get deleteBudgetLabel => 'Delete budget';

  @override
  String get friendsHub => 'Friends hub';

  @override
  String friendsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends',
      one: '1 friend',
    );
    return '$_temp0';
  }

  @override
  String get addFriend => 'Add friend';

  @override
  String get friendIdentifierHint => 'Email or username';

  @override
  String get sendInvite => 'Send invite';

  @override
  String friendRequestSentTo(String name) {
    return 'Friend request sent to $name';
  }

  @override
  String friendsTabLabel(int count) {
    return 'Friends ($count)';
  }

  @override
  String pendingTabLabel(int count) {
    return 'Pending ($count)';
  }

  @override
  String get noFriendsYet => 'No friends added yet.';

  @override
  String get noFriendsHint =>
      'Invite someone with their email or username above!';

  @override
  String get friendActive => 'Active';

  @override
  String get receivedRequests => 'Received';

  @override
  String get sentRequests => 'Sent';

  @override
  String get awaitingResponse => 'Awaiting response';

  @override
  String get noPendingRequests => 'No pending friendship requests.';

  @override
  String get acceptRequest => 'Accept';

  @override
  String get rejectRequest => 'Reject';

  @override
  String friendsConnected(String name) {
    return 'You and $name can now split expenses together';
  }

  @override
  String get friendRequestRejected => 'Request rejected';

  @override
  String get couldNotLoadFriends => 'Could not load friends';

  @override
  String get splitTitle => 'Split';

  @override
  String get youLent => 'You Lent';

  @override
  String get youOwe => 'You Owe';

  @override
  String get netTotal => 'Net total';

  @override
  String get addGroup => 'Group';

  @override
  String get addSplit => 'Split';

  @override
  String get noGroupsYet => 'No groups yet';

  @override
  String get createFirstGroup => 'Create your first group';

  @override
  String groupOwedToYou(String amount) {
    return 'Owed to you +$amount';
  }

  @override
  String groupYouOwe(String amount) {
    return 'You owe -$amount';
  }

  @override
  String get groupSettledUp => 'Settled up';

  @override
  String groupTotalSpent(String amount) {
    return '$amount spent';
  }

  @override
  String get createGroupTitle => 'Create group';

  @override
  String get groupNameLabel => 'Group name';

  @override
  String get groupNameHint => 'e.g. Goa Trip';

  @override
  String get groupDescriptionLabel => 'Description';

  @override
  String get groupAddFriends => 'Add friends';

  @override
  String get groupNoFriends =>
      'You have no friends yet. Add some on the Friends tab.';

  @override
  String get groupNameRequired => 'Please enter a group name';

  @override
  String get createGroupButton => 'Create group';

  @override
  String get couldNotLoadSplit => 'Could not load groups';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get addMember => 'Add member';

  @override
  String get addMemberNoFriends =>
      'All your friends are already in this group.';

  @override
  String get leaveGroup => 'Leave group';

  @override
  String get deleteGroup => 'Delete group';

  @override
  String get leaveGroupBody =>
      'You will no longer see this group. Your balance must be settled first.';

  @override
  String get deleteGroupBody =>
      'Its expenses are kept as non-group expenses. This cannot be undone.';

  @override
  String get groupMenu => 'Group menu';

  @override
  String get settleUp => 'Settle Up';

  @override
  String get balancesTitle => 'Balances';

  @override
  String get simplifyDebts => 'Simplify debts';

  @override
  String get simplifyInfoOn =>
      'Balances are netted across the whole group, so everyone makes the fewest possible payments. You may pay someone who didn\'t share that expense with you.';

  @override
  String get simplifyInfoOff =>
      'Each person settles only with the people they actually shared expenses with.';

  @override
  String debtYouOwe(String name, String amount) {
    return 'You owe $name $amount';
  }

  @override
  String debtOwesYou(String name, String amount) {
    return '$name owes you $amount';
  }

  @override
  String debtOwes(String from, String to, String amount) {
    return '$from owes $to $amount';
  }

  @override
  String payAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String get recordPaymentReceived => 'Record payment received';

  @override
  String get allSettledUp => 'Everyone is all settled up in this group!';

  @override
  String get groupExpensesTitle => 'Expenses';

  @override
  String get noGroupExpenses => 'No expenses in this group yet';

  @override
  String paidByName(String name, String amount) {
    return '$name paid $amount';
  }

  @override
  String rowYouLent(String amount) {
    return 'you lent $amount';
  }

  @override
  String get rowAllSettled => 'all settled';

  @override
  String rowYouOweAmount(String amount) {
    return 'you owe $amount';
  }

  @override
  String get rowSettled => 'settled';

  @override
  String get rowNotInvolved => 'not involved';

  @override
  String rowYouPaid(String amount) {
    return 'you paid $amount';
  }

  @override
  String get rowYouReceived => 'you received';

  @override
  String get rowPayment => 'payment';

  @override
  String get groupNotFound => 'This group no longer exists';

  @override
  String get settleUpTitle => 'Settle up';

  @override
  String get settleUpNote =>
      'This only records a payment made elsewhere. No money moves.';

  @override
  String get settlePaidBy => 'Paid by';

  @override
  String get settlePaidTo => 'Paid to';

  @override
  String get settleAmount => 'Amount';

  @override
  String get recordPayment => 'Record payment';

  @override
  String get paymentRecorded => 'Payment recorded';

  @override
  String get youLabel => 'You';

  @override
  String get groupMissingError => 'Could not update the group';

  @override
  String get splitDetailTitle => 'Split expense';

  @override
  String summaryYouLent(String amount) {
    return 'You lent $amount';
  }

  @override
  String summaryYouOwe(String amount) {
    return 'You owe $amount';
  }

  @override
  String get summaryEveryoneSettled => 'Everyone settled';

  @override
  String get summaryYourShareSettled => 'Your share is settled';

  @override
  String get summaryNotSplit => 'Not split';

  @override
  String get summaryNotInvolved => 'You are not involved';

  @override
  String get paidByTitle => 'Paid by';

  @override
  String get paidToTitle => 'Paid to';

  @override
  String splitBetween(int count) {
    return 'Split between ($count)';
  }

  @override
  String get sharePaidOwn => 'Paid · own share';

  @override
  String get shareSettled => 'Settled';

  @override
  String shareOwes(String name) {
    return 'Owes $name';
  }

  @override
  String get settleMyShare => 'Settle my share';

  @override
  String get markAsReceived => 'Mark as received';

  @override
  String get settleShareTitle => 'Mark this share as paid?';

  @override
  String get settleShareBody => 'This cannot be undone.';

  @override
  String get deleteSplitBody =>
      'This action is permanent and will recalculate balances for everyone.';

  @override
  String get expenseNotFound => 'Expense not found';

  @override
  String get groupLabel => 'Group';

  @override
  String get analyticsTitle => 'Analytics';

  @override
  String get tabOverview => 'Overview';

  @override
  String get tabTrends => 'Trends';

  @override
  String get tabBudget => 'Budget';

  @override
  String get statSpent => 'Spent';

  @override
  String get statIncome => 'Income';

  @override
  String get statSaved => 'Saved';

  @override
  String get whatStandsOut => 'What stands out';

  @override
  String get insightNoSpending => 'No spending recorded this month yet.';

  @override
  String insightMore(String percent, String amount) {
    return 'You spent $percent% more than last month ($amount more).';
  }

  @override
  String insightLess(String percent, String amount) {
    return 'You spent $percent% less than last month ($amount less).';
  }

  @override
  String get insightSame => 'Your spending is about the same as last month.';

  @override
  String insightTopCategory(String name, String percent, String amount) {
    return '$name is your biggest category: $percent% of spending ($amount).';
  }

  @override
  String insightJump(String name, String percent) {
    return '$name is up $percent% compared with last month.';
  }

  @override
  String insightBusiestDay(String day, String amount) {
    return 'You usually spend the most on ${day}s (about $amount a day).';
  }

  @override
  String insightSaved(String percent) {
    return 'You saved $percent% of your income this month. Nice.';
  }

  @override
  String insightOverspent(String amount) {
    return 'You spent $amount more than you earned this month.';
  }

  @override
  String insightBudgetOver(String amount) {
    return 'You are $amount over your budget.';
  }

  @override
  String insightBudgetOffPace(String projected, String over, String safe) {
    return 'At this pace you will spend $projected, which is $over over budget. Try $safe a day.';
  }

  @override
  String insightBudgetOnTrack(String safe) {
    return 'You are on track with your budget. You can spend $safe a day.';
  }

  @override
  String get chartCategories => 'Where it went';

  @override
  String get chartCategoriesHint =>
      'Share of this month\'s spending by category';

  @override
  String get chartNoData => 'Nothing to show for this month yet';

  @override
  String get chartVersusLast => 'This month vs last month';

  @override
  String get chartVersusLastHint =>
      'Spending by category compared with the month before';

  @override
  String get chartSixMonths => 'Last 6 months';

  @override
  String get chartSixMonthsHint => 'Income and spending month by month';

  @override
  String get legendIncome => 'Income';

  @override
  String get legendSpent => 'Spent';

  @override
  String get chartDaily => 'Day by day';

  @override
  String get chartDailyHint => 'Running total of spending through the month';

  @override
  String get chartWeekdays => 'By weekday';

  @override
  String get chartWeekdaysHint => 'Average spending on days you spent';

  @override
  String get budgetNone => 'No active budget';

  @override
  String get budgetNoneHint =>
      'Create a budget to see progress, pace and projection.';

  @override
  String get budgetProgress => 'Budget progress';

  @override
  String budgetUsedPercent(String percent) {
    return '$percent% used';
  }

  @override
  String get budgetLeft => 'Left';

  @override
  String get budgetSafePerDay => 'Safe per day';

  @override
  String get budgetDaysLeft => 'Days left';

  @override
  String get budgetProjection => 'Projected spend';

  @override
  String get budgetBurn => 'Burn chart';

  @override
  String get budgetBurnHint => 'Actual spending against an even pace';

  @override
  String get legendActual => 'Actual';

  @override
  String get legendIdeal => 'Even pace';

  @override
  String get shortcutBudgetCaption => 'Spending limits and allowance';

  @override
  String get splitFormTitle => 'Split an expense';

  @override
  String get groupExpenseTitle => 'Add group expense';

  @override
  String get splitWithLabel => 'Split with';

  @override
  String get splitWithGroup => 'A group';

  @override
  String get splitWithFriends => 'Friends';

  @override
  String get splitNoGroups =>
      'You are not in any group yet. Create one on the Split screen.';

  @override
  String get splitNoFriends => 'Add a friend first';

  @override
  String get splitPeopleLabel => 'People';

  @override
  String get splitSelectEveryone => 'Select everyone';

  @override
  String get splitPaidBy => 'Paid by';

  @override
  String get splitMethodLabel => 'Split method';

  @override
  String get methodEqual => 'Equally';

  @override
  String get methodExact => 'Amounts';

  @override
  String get methodPercent => 'Percent';

  @override
  String get methodShares => 'Shares';

  @override
  String splitShareHint(String amount) {
    return '$amount each';
  }

  @override
  String splitSummaryEqual(String payer) {
    return 'Paid by $payer · split equally';
  }

  @override
  String get splitAddButton => 'Add split';

  @override
  String get splitChooseWho => 'Choose who to split with';

  @override
  String get splitNobodySelected => 'Select at least one person';

  @override
  String get splitProblemAmount => 'Enter an amount first';

  @override
  String get splitProblemExactMissing => 'Enter an amount for everyone';

  @override
  String splitProblemExactUnder(String amount) {
    return '$amount is still left to assign';
  }

  @override
  String splitProblemExactOver(String amount) {
    return '$amount too much assigned';
  }

  @override
  String get splitProblemPercentMissing => 'Enter a percent for everyone';

  @override
  String splitProblemPercentTotal(String percent) {
    return 'Percentages add up to $percent%, not 100%';
  }

  @override
  String get splitProblemShares => 'Shares must be more than 0';

  @override
  String get splitProblemTooSmall =>
      'The amount is too small to split between this many people';

  @override
  String get splitInputExact => 'Amount';

  @override
  String get splitInputPercent => '%';

  @override
  String get splitInputShares => 'Shares';

  @override
  String get tabHistory => 'History';

  @override
  String historyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get historyTotalSpent => 'Total spent';

  @override
  String get historyMonthly => 'Month by month';

  @override
  String get historyMonthlyHint =>
      'Personal and shared spending, with what you paid for others';

  @override
  String get historyByCategory => 'By category';

  @override
  String get historyByCategoryHint => 'Where your spending went in this period';

  @override
  String get historyGroups => 'Your share vs group total';

  @override
  String get historyGroupsHint =>
      'What you spent in each group compared with the whole group';

  @override
  String historyShareOfTotal(String share, String total) {
    return '$share of $total';
  }

  @override
  String get legendPersonal => 'Personal';

  @override
  String get legendShared => 'Shared';

  @override
  String get legendLent => 'Paid for others';

  @override
  String get couldNotLoadHistory => 'Could not load history';

  @override
  String get paymentMethodLabel => 'Payment method';

  @override
  String get holdToDelete => '(hold to delete)';

  @override
  String get addMethod => 'Add method';

  @override
  String get addCategory => 'Add category';

  @override
  String get saveShort => 'Save';

  @override
  String get methodHint => 'e.g. Paytm, SBI, Amazon Pay...';

  @override
  String get categoryAddHint => 'e.g. Groceries, Gym, OTT...';

  @override
  String get deleteMethodTitle => 'Delete payment method?';

  @override
  String get deleteCategoryTitle => 'Delete category?';

  @override
  String deleteMethodBody(String name) {
    return 'This will remove \"$name\" from your payment methods.';
  }

  @override
  String deleteCategoryBody(String name) {
    return 'This will remove \"$name\" from your categories.';
  }

  @override
  String get cannotDeleteTitle => 'Cannot delete';

  @override
  String cannotDeleteMethod(String name) {
    return 'Cannot delete \"$name\". At least one payment method is required.';
  }

  @override
  String cannotDeleteCategory(String name) {
    return 'Cannot delete \"$name\". At least one category is required.';
  }

  @override
  String get gotIt => 'Got it';
}
