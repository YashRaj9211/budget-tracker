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
  String get welcomeTitle => 'Track what you spend. Split what you share';

  @override
  String get welcomeDescription =>
      'Your daily budget and the bills you share with friends, in one place';

  @override
  String get createAccount => 'Create account';

  @override
  String get haveAccountLink => 'I already have an account';

  @override
  String get authLoadingSignIn => 'Signing you in';

  @override
  String get authLoadingSetup => 'Setting up your budget';

  @override
  String get authLoadingHint => 'This takes a few seconds';

  @override
  String get signIn => 'Sign in';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitlePassword =>
      'Sign in to access your budget and split balances';

  @override
  String get loginSubtitleCode =>
      'Sign in password-free with a secure email code';

  @override
  String get loginCodeTitle => 'Check your email';

  @override
  String loginCodeSubtitle(String email) {
    return 'We sent a 6-digit code to $email';
  }

  @override
  String get signupTitle => 'Create your account';

  @override
  String get signupSubtitle =>
      'Join divvit to track your budget and split bills';

  @override
  String get signupCodeTitle => 'Check your email';

  @override
  String signupCodeSubtitle(String email) {
    return 'We sent a 6-digit code to $email';
  }

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fullNameHint => 'e.g. Yash Raj';

  @override
  String get usernameLabel => 'Username';

  @override
  String get usernameHint => 'yashraj';

  @override
  String get emailLabel => 'Email';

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
  String get usernameChecking => 'Checking availability…';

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
  String get verifyAndCreateAccount => 'Verify and create account';

  @override
  String get sendVerificationCode => 'Send Verification Code';

  @override
  String get verifyAndSignIn => 'Verify and sign in';

  @override
  String get processing => 'Processing…';

  @override
  String get codeSentTo => 'Code sent to';

  @override
  String get changeDetails => 'Change details';

  @override
  String get changeEmail => 'Change email';

  @override
  String get resendCode => 'Resend code';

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
  String get detailsTitle => 'Expense details';

  @override
  String get detailType => 'Type';

  @override
  String get detailCategory => 'Category';

  @override
  String get detailDate => 'Date';

  @override
  String get detailTimeAdded => 'Added at';

  @override
  String get detailCountsInBudget => 'Counts in budget';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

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
  String get totalLimit => 'Total budget limit (₹)';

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
  String get budgetOverlapWarning =>
      'This overlaps another budget. Home shows only one at a time.';

  @override
  String get saveBudget => 'Save budget target';

  @override
  String get savedBudgets => 'Saved budgets';

  @override
  String get noBudgetsYet => 'No budgets saved yet';

  @override
  String get noBudgetsBody =>
      'Create your first spending ceiling above to track daily allowances and receive threshold warnings.';

  @override
  String get phaseActive => 'Active';

  @override
  String get phaseUpcoming => 'Upcoming';

  @override
  String get phasePast => 'Past';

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
  String get groupSettledUp => 'Settled up';

  @override
  String get createGroupTitle => 'Create group';

  @override
  String get groupNameLabel => 'Group name';

  @override
  String get groupNameHint => 'e.g. Goa Trip 🏖️, Roommates 🏠';

  @override
  String get groupDescriptionLabel => 'Description';

  @override
  String get groupDescriptionHint => 'e.g. Shared expenses for our trip';

  @override
  String get groupColorTheme => 'Color theme';

  @override
  String get groupColorMint => 'Mint';

  @override
  String get groupColorLavender => 'Lavender';

  @override
  String get groupColorPink => 'Pink';

  @override
  String get groupColorBlue => 'Blue';

  @override
  String get groupColorYellow => 'Yellow';

  @override
  String get groupNoFriends =>
      'You have no friends yet. Add some on the Friends tab.';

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
  String get groupOptions => 'Group options';

  @override
  String get leaveGroup => 'Leave group';

  @override
  String get deleteGroup => 'Delete group';

  @override
  String get settleUp => 'Settle Up';

  @override
  String get simplifyDebts => 'Simplify debts';

  @override
  String get simplifyInfoOn =>
      'Balances are netted across the whole group, so everyone makes the fewest possible payments. You may pay someone who didn\'t share that expense with you.';

  @override
  String get simplifyInfoOff =>
      'Each person settles only with the people they actually shared expenses with.';

  @override
  String payAmount(String amount) {
    return 'Pay $amount';
  }

  @override
  String get recordPaymentReceived => 'Record payment received';

  @override
  String get allSettledUp => 'Everyone is all settled up in this group!';

  @override
  String get noGroupExpenses => 'No expenses in this group yet';

  @override
  String get groupNotFound => 'This group no longer exists';

  @override
  String get recordPayment => 'Record payment';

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
  String get settleMyShare => 'Settle now';

  @override
  String get markAsReceived => 'Mark as received';

  @override
  String get deleteSplitBody =>
      'This action is permanent and will recalculate balances for everyone.';

  @override
  String get expenseNotFound => 'Expense not found';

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
    return 'You are over budget by $amount.';
  }

  @override
  String insightBudgetOffPace(String projected, String over, String safe) {
    return 'At this pace you will spend about $projected — $over over your budget. Try to stay under $safe a day.';
  }

  @override
  String insightBudgetOnTrack(String safe) {
    return 'You are on track. You can spend about $safe a day and stay within budget.';
  }

  @override
  String get chartCategories => 'Where the money went';

  @override
  String get chartCategoriesHint => 'Share of this month\'s spending';

  @override
  String get chartVersusLastHint => 'Which categories went up or down';

  @override
  String get chartSixMonths => 'Last 6 months';

  @override
  String get chartSixMonthsHint => 'Income, expenses and what you kept';

  @override
  String get legendIncome => 'Income';

  @override
  String get chartDaily => 'Day by day';

  @override
  String get chartDailyHint => 'Bars = spent that day, line = running total';

  @override
  String get chartWeekdays => 'Which days cost most';

  @override
  String get chartWeekdaysHint =>
      'Average spending by weekday (highest is highlighted)';

  @override
  String get budgetNone => 'No active budget';

  @override
  String get budgetNoneHint =>
      'Create a budget with a date range to see how your spending compares.';

  @override
  String get budgetLeft => 'Left';

  @override
  String get budgetSafePerDay => 'Safe / day';

  @override
  String get budgetDaysLeft => 'Days left';

  @override
  String get budgetBurn => 'Budget burn-down';

  @override
  String get budgetBurnHint =>
      'Stay under the dotted line to be on an even pace';

  @override
  String get shortcutBudgetCaption => 'Configure allowance';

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
  String get historyMonthly => 'Monthly spending';

  @override
  String get historyMonthlyHint =>
      'Paid for yourself + your share of split bills';

  @override
  String get historyByCategory => 'By category';

  @override
  String get historyGroups => 'Groups';

  @override
  String get historyGroupsHint => 'Your share vs what the group spent';

  @override
  String get legendPersonal => 'Personal';

  @override
  String get legendShared => 'My share of splits';

  @override
  String get legendLent => 'Paid for others';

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

  @override
  String get openMenu => 'Open menu';

  @override
  String get closeMenu => 'Close menu';

  @override
  String get splitSharedBy => 'Shared by';

  @override
  String get splitChange => 'Change';

  @override
  String get splitDone => 'Done';

  @override
  String get splitFindPerson => 'Find a person';

  @override
  String get splitGroupLabel => 'Group';

  @override
  String get splitSelectGroup => 'Select a group...';

  @override
  String get splitChooseGroup => 'Choose a group';

  @override
  String get splitNoOneYet => 'No one to show yet.';

  @override
  String get splitNoMembersNote =>
      'No members selected — will be added as a group expense without splits.';

  @override
  String get splitHintEqual => 'Everyone pays the same';

  @override
  String get splitHintExact =>
      'Type what each person owes. The last one is filled in for you.';

  @override
  String get splitHintPercent =>
      'Must add up to 100%. The last one is filled in for you.';

  @override
  String get splitHintShares => 'e.g. 2 shares vs 1 share';

  @override
  String get splitPaidByYou => 'Paid by you';

  @override
  String splitPaidByName(String name) {
    return 'Paid by $name';
  }

  @override
  String get splitNotSplit => 'not split';

  @override
  String get splitByEqual => 'split equally';

  @override
  String get splitByExact => 'split by amounts';

  @override
  String get splitByPercent => 'split by percent';

  @override
  String get splitByShares => 'split by shares';

  @override
  String get splitOnePerson => '1 person';

  @override
  String splitPeopleCount(int count) {
    return '$count people';
  }

  @override
  String splitTwoNames(String first, String second) {
    return '$first and $second';
  }

  @override
  String splitManyNames(String first, String second, int count) {
    return '$first, $second and $count more';
  }

  @override
  String splitEachShare(String amount) {
    return '$amount each';
  }

  @override
  String get splitSelectPerson => 'Select person...';

  @override
  String confirmAmount(String amount) {
    return 'Confirm $amount';
  }

  @override
  String get shareReceived => 'Received';

  @override
  String get splitExpensesTitle => 'Split expenses';

  @override
  String get yourGroups => 'Your groups';

  @override
  String get loadingGroups => 'Loading split groups…';

  @override
  String get noGroupsBody =>
      'Create a group with friends, roommates, or trip mates to split bills effortlessly.';

  @override
  String get totalSpentLabel => 'Total spent';

  @override
  String get owedToYouLabel => 'Owed to you';

  @override
  String get youOweLabel => 'You owe';

  @override
  String get balancesAndSettlement => 'Member Balances & Settlement';

  @override
  String groupExpensesCount(int count) {
    return 'Group Expenses ($count)';
  }

  @override
  String get addMembersTitle => 'Add members to group';

  @override
  String get addMembersSelect => 'Select friends to add';

  @override
  String get addMembersNone => 'No more friends available to add.';

  @override
  String get addMembersButton => 'Add members';

  @override
  String groupMembersCount(int count) {
    return 'Add members ($count)';
  }

  @override
  String get creatorYou => 'You (Creator)';

  @override
  String get alwaysIncluded => 'Always included';

  @override
  String get deleteExpenseTitle => 'Delete expense?';

  @override
  String get expenseToDelete => 'Expense to delete';

  @override
  String deleteExpenseWarning(String group) {
    return 'This action is permanent and will recalculate balances for everyone in $group.';
  }

  @override
  String get deleteExpenseConfirm => 'Yes, Delete Expense';

  @override
  String get settlementBadge => 'Settlement';

  @override
  String get settlePayer => 'Payer';

  @override
  String get settleRecipient => 'Recipient';

  @override
  String get settleEnterAmount => 'Enter amount';

  @override
  String get settlePresets => 'Quick presets';

  @override
  String get recordSettlementTitle => 'Record settlement';

  @override
  String get captionYouPaid => 'you paid';

  @override
  String get captionNotSplit => 'not split';

  @override
  String get captionYouReceived => 'you received';

  @override
  String get captionPayment => 'payment';

  @override
  String get captionYouLent => 'you lent';

  @override
  String get captionAllSettled => 'all settled';

  @override
  String get captionSettled => 'settled';

  @override
  String get captionYouOwe => 'you owe';

  @override
  String get captionNotInvolved => 'not involved';

  @override
  String get simplifyHowTitle => 'How simplify debts works';

  @override
  String simplifyCurrently(String state) {
    return 'Currently $state.';
  }

  @override
  String get stateOn => 'on';

  @override
  String get stateOff => 'off';

  @override
  String get confirmLabel => 'Confirm';

  @override
  String get deleteExpenseAction => 'Delete split expense';

  @override
  String get viewDetailsAction => 'View details';

  @override
  String debtsOwesYouLine(String name) {
    return '$name owes you';
  }

  @override
  String debtsYouOweLine(String name) {
    return 'You owe $name';
  }

  @override
  String debtsOwesLine(String from, String to) {
    return '$from owes $to';
  }

  @override
  String get simplifyOnLabel => 'On:';

  @override
  String get simplifyOffLabel => 'Off:';

  @override
  String groupMembersTotal(int count) {
    return '$count Members';
  }

  @override
  String paidAmountSuffix(String amount) {
    return 'paid $amount';
  }

  @override
  String get sourceDevice => 'This device';

  @override
  String get sourceAccount => 'My account';

  @override
  String get chartNothingYet => 'Nothing to show yet';

  @override
  String get chartOthers => 'Others';

  @override
  String get chartNoExpenses => 'No expenses this month';

  @override
  String chartMonthVsMonth(String current, String previous) {
    return '$current vs $previous';
  }

  @override
  String get chartCompareEmpty => 'Add expenses to compare months';

  @override
  String get chartAccounts => 'Accounts';

  @override
  String get chartAccountsHint => 'Money in and out of each account';

  @override
  String get chartNoTransactions => 'No transactions this month';

  @override
  String get legendIn => 'In';

  @override
  String get legendOut => 'Out';

  @override
  String get legendExpenses => 'Expenses';

  @override
  String get legendSavings => 'Savings';

  @override
  String get chartNotEnoughHistory => 'Not enough history yet';

  @override
  String get chartSavingsRateCaption => 'Share of income saved each month';

  @override
  String get legendSpentThatDay => 'Spent that day';

  @override
  String get legendRunningTotal => 'Running total';

  @override
  String chartDayTitle(String day) {
    return 'Day $day';
  }

  @override
  String get legendAveragePerDay => 'Average per day';

  @override
  String get chartEvenPace => 'Even pace';

  @override
  String get chartYouSpent => 'You spent';

  @override
  String get chartLimit => 'Limit';

  @override
  String get versusLastMonth => 'vs last month';

  @override
  String get changeNewLastMonth => 'New · no data for last month';

  @override
  String changeNewFor(String month) {
    return 'New · no data for $month';
  }

  @override
  String get changeNone => 'No change';

  @override
  String changeHigher(String percent) {
    return '$percent% higher';
  }

  @override
  String changeLower(String percent) {
    return '$percent% lower';
  }

  @override
  String percentOfIncome(String percent) {
    return '$percent% of income';
  }

  @override
  String get noIncomeYet => 'No income yet';

  @override
  String get yourBudget => 'Your budget';

  @override
  String get budgetOnTrack => 'On track';

  @override
  String get budgetOverBudget => 'Over budget';

  @override
  String get budgetWatchOut => 'Watch out';

  @override
  String budgetOfLimit(String limit) {
    return 'of $limit';
  }

  @override
  String budgetUsedRange(String percent, String start, String end) {
    return '$percent% used · $start to $end';
  }

  @override
  String get budgetOverBy => 'Over by';

  @override
  String get budgetPaceBefore => 'At your current pace you will spend about ';

  @override
  String budgetPaceAfter(String date) {
    return ' by $date.';
  }

  @override
  String get accountAnalyticsError =>
      'Could not load your account analytics. Check your connection and try again.';

  @override
  String get loadingEllipsis => 'Loading…';

  @override
  String spentInMonths(String months) {
    return 'Spent in $months months';
  }

  @override
  String get accountNoSpending => 'No spending in this period';

  @override
  String get accountNoCategories => 'No categorised spending yet';

  @override
  String get accountNoGroups => 'No group spending yet';

  @override
  String get legendGroupTotal => 'Group total';

  @override
  String get legendMyShare => 'My share';

  @override
  String rangeMonths(String months) {
    return '$months months';
  }

  @override
  String get statusProcessing => 'Processing...';

  @override
  String get statusSuccess => 'Success!';

  @override
  String get statusNiceOne => 'Nice one!';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusGotIt => 'Got it';

  @override
  String get friendsSendingTitle => 'Sending invite...';

  @override
  String friendsSendingMessage(String name) {
    return 'Sending friend request to $name';
  }

  @override
  String get friendsInviteSent => 'Invite sent!';

  @override
  String get friendsConnectingTitle => 'Connecting...';

  @override
  String friendsConnectingMessage(String name) {
    return 'Connecting with $name';
  }

  @override
  String get friendsConnectedTitle => 'Connected!';

  @override
  String get friendFallbackName => 'friend';

  @override
  String groupCreatingMessage(String name) {
    return 'Setting up split group \"$name\"';
  }

  @override
  String groupCreatedMessage(String name) {
    return 'Group \"$name\" created successfully';
  }

  @override
  String get statusDone => 'Done';

  @override
  String get settleProcessingMessage =>
      'Your settlement transfer is processing';

  @override
  String settleSuccessMessage(String amount, String name) {
    return '$amount settlement to $name was successful';
  }

  @override
  String get membersAddingTitle => 'Adding Members...';

  @override
  String membersAddingMessage(String name) {
    return 'Adding selected friends to \"$name\"';
  }

  @override
  String membersAddedMessage(String name) {
    return 'Members added to \"$name\" successfully';
  }

  @override
  String get expenseDeletingTitle => 'Deleting expense...';

  @override
  String get expenseDeletingMessage => 'Removing expense from group';

  @override
  String get expenseDeletedTitle => 'Expense deleted';

  @override
  String get expenseDeletedMessage => 'The group expense has been deleted';

  @override
  String get simplifyErrorTitle => 'Could not update';

  @override
  String get simplifyErrorMessage => 'Check your connection and try again';

  @override
  String get emailNone => 'None';

  @override
  String get budgetSavedBang => 'Saved!';

  @override
  String get alertThresholdLabel => 'Alert threshold (%)';

  @override
  String get threshold50 => '50% used (Early warning)';

  @override
  String get threshold75 => '75% used';

  @override
  String get threshold80 => '80% used (Recommended)';

  @override
  String get threshold90 => '90% used (Late alert)';

  @override
  String get threshold100 => '100% used (Hard limit)';

  @override
  String get budgetPeriodLabel => 'Budget period';

  @override
  String get dailyAllowanceLabel => 'Daily allowance';

  @override
  String budgetPerDay(String amount) {
    return '$amount / day';
  }

  @override
  String get alertTriggersAt => 'Alert triggers at';

  @override
  String alertTriggerValue(String amount, int percent) {
    return '$amount ($percent%)';
  }

  @override
  String get budgetSavingTitle => 'Saving budget target...';

  @override
  String budgetSavingMessage(String amount, int days) {
    return 'Allocating $amount for $days days';
  }

  @override
  String get budgetSavedTitle => 'Budget saved!';

  @override
  String budgetSavedMessage(String start, String end) {
    return 'Budget set for $start → $end';
  }

  @override
  String get savedBudgetsHint => 'Active, upcoming, and archived periods';

  @override
  String budgetRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String alertAtPercent(int percent) {
    return 'Alert at $percent%';
  }

  @override
  String budgetPerDayShort(String amount) {
    return '$amount/day';
  }

  @override
  String get budgetDeletePrompt => 'Delete?';

  @override
  String get confirmDeleteLabel => 'Confirm delete';

  @override
  String get budgetDeletingTitle => 'Deleting budget...';

  @override
  String get budgetDeletingMessage => 'Removing budget cycle';

  @override
  String get budgetRemovedTitle => 'Budget removed';

  @override
  String get budgetRemovedMessage => 'The budget period has been deleted';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesHint => 'For classifying your expenses';

  @override
  String get paymentMethodsTitle => 'Payment methods';

  @override
  String get paymentMethodsHint => 'Accounts or cards used';

  @override
  String deleteNamed(String name) {
    return 'Delete $name';
  }

  @override
  String get detailAccount => 'Account';

  @override
  String get detailSync => 'Sync';

  @override
  String get syncPending => 'Not synced yet';

  @override
  String get syncDone => 'Synced';

  @override
  String get settlingTitle => 'Settling...';

  @override
  String get settlingMine => 'Marking your share as settled';

  @override
  String settlingOther(String name) {
    return 'Marking $name\'s share as settled';
  }

  @override
  String get settledTitle => 'Settled!';

  @override
  String settledMessage(String amount) {
    return '$amount marked as settled for this expense';
  }
}
