# 05. Screens

Every data screen has: skeleton while first loading, empty state, full-screen error with **Retry** when there is nothing to show, pull-to-refresh, and a small "Offline · showing saved data" banner when data comes from the cache.

Every submit button is disabled while its request runs. On failure the form stays open with the server's message. Deletes always ask for confirmation.

Web references are under `web/src/`.

## Auth

Reference: `pages/Auth.tsx`

**Welcome:** mint gradient header with a wave edge, logo, "divvit", "budget • track • split", heading "Smart Spending", buttons **Create Account** and **Sign In**.

**Login:** email, password with show/hide, **Sign In**, and a switch to "Sign in with a code". After a wrong password, make the code option more visible: there is no password reset, so this is how someone gets back in.

**Sign-up:** full name, username, email, password, optional phone.
- Suggest a username from the name (lowercase letters and digits) until the user edits it.
- Check availability 350 ms after typing stops. Show checking / available / the server's `reason`. If the check itself fails, do not block.
- Submit requests the code and opens the code screen. The account is created only when the code is sent with the rest of the form, so keep the form values in the bloc.

**Code:** six boxes, numeric keyboard, auto-advance, paste support, auto-submit on the last digit, SMS/email autofill hint. **Resend** is available after 30 s. Going back keeps the form values.

| Check | Message |
|---|---|
| Empty name | Please enter your full name |
| Bad username | Username must be 3-20 characters: letters, numbers or underscore |
| Short password | Password must be at least 6 characters |

Done when: all three ways in work, a 409 on sign-up returns to the username field, and reopening the app goes straight to Home.

## Home

Reference: `pages/Home.tsx`, `components/home/`, `components/budget/DailyBudgetCard.tsx`, `components/transaction/`

Top to bottom:

1. **Month switcher:** `‹ December 2026 ›`.
2. **Budget card** (dark). Always about *today*, whichever month is selected. Shows the date range, a settings icon to `/budget`, "Today's allowance" in large text, an Under / Over budget chip, progress bar, "₹1,200 of ₹3,000", "20 days left". Tapping it filters the list to expenses counted in this budget, with **Show all** to go back. Without a budget: "No active budget" and **Create Budget**.
3. **Snapshot:** spent this month, change vs last month, running-total sparkline, category bar with the top 3, link to Analytics. Hidden when nothing was spent.
4. **Transactions** grouped by day. Row: icon, description, chips (category, Split, Not in budget), time, amount, and the extra line from `04-domain-rules.md`.
5. **Floating add button** above the bottom bar.

Tapping a row opens details: `/transaction/:id` for personal and income, `/split/expense/:id` for splits. Web swaps the amount for small icon buttons; those are too small for touch.

Empty: "No transactions this month" / "Tap + to add your first expense".

Refresh the date-based values when the app resumes and at midnight.

**Transaction details** (`pages/TransactionDetails.tsx`): icon, description, amount, type, category, date, time added, counts in budget. Actions: **Edit**, **Delete**.

Done when: totals match the web app for the same account and month, and adding a split in a group updates Home without a manual refresh.

## Add / edit transaction

Reference: `components/transaction/AddTransactionForm.tsx`, `components/split/SplitSummary.tsx`, `components/split/SplitExpenseFields.tsx`, `hooks/useSplitDraft.ts`

One bottom sheet with the submit button fixed at the bottom. A switch at the top: **Expense / Income / Split**. Split is hidden when editing. Opened from the Split tab it is split-only; opened from a group, the group is also fixed. In both cases the switch is hidden.

| Field | Behaviour |
|---|---|
| Amount | Focused on open, maths allowed |
| What was it for? | **Optional.** Hint "e.g. Chai tapri, Auto fare, Blinkit". If blank, send the category name, or "Income" for income, because the server requires a description |
| Split summary | Split only, see below |
| Date | Today, Yesterday, Pick date |
| Category | Starts at Food and follows the suggestion. For income it is optional and starts empty. When editing, keep the saved value |
| Count in budget | Expense only, on by default |

### Split summary

Splitting is **one step**. A single row says how the bill is divided, with **Change** to open the details and **Done** to close them:

> **Goa Trip**
> Paid by you · split equally · ₹250 each

In friends mode the title is the names: "Bilal and Chitra" or "Bilal, Chitra and 2 more". Most splits need no changes. Open the details automatically when the app cannot know who to split with, or when submit finds a problem in the split.

| Detail | Behaviour |
|---|---|
| Split with | **A group** or **Friends** |
| Group | Your groups. None: "You are not in any group yet. Create one on the Split screen." |
| People | Chips to tap. Search box from 10 people. "Select everyone" in group mode |
| Paid by | Anyone in the list, default You |
| Split method | Equally, Amounts, Percent, Shares. Changing it clears the typed values |
| Per person | Inputs for every method except Equally, with the calculated share for Percent and Shares. The last blank is filled in |

- **Remember the last choice** per user on the phone: group or friends, which group, which friends. Ignore people and groups that no longer exist. Clear it on logout.
- Without a saved choice: a group selects everyone; friends selects only You, or both when you have one friend.
- Changing group or mode resets people, values and payer.
- Do not show "Enter an amount first" until the user submits.
- Friends mode needs at least one person other than the payer: "Choose who to split with". With no friends: "Add a friend first". You must also be the payer or a participant, or the server returns 403.
- Group mode with nobody selected is allowed: "No members selected. This will be added as a group expense without splits."

If a create times out, say "We couldn't confirm this was saved", refresh the list, and let the user decide. Do not resend automatically.

Done when: each split method sends shares that add up exactly, a payer other than You works in both modes, and a repeat split with the same group needs only an amount and one tap.

## Budget settings

Reference: `pages/Budget.tsx`, `components/budget/`

Form: presets (This month, Next 30 / 14 / 7 days), start and end date, total limit with quick amounts (5,000 / 10,000 / 20,000 / 50,000), and a live summary of days and daily allowance. Changing the start sets the end to 29 days later.

Validation: "End date must be on or after start date.", "Please enter a budget limit greater than 0."

List: active first, then upcoming, then past. Each shows its range, limit, amount spent and a delete button. If a new budget overlaps another one, warn that Home shows only one at a time.

Create the UUID once when the form opens and reuse it on retry.

## Split

Reference: `pages/Split.tsx`, `components/split/GroupCard.tsx`

- Three tiles: **You Lent**, **You Owe**, **Net total**.
- **+ Group** and **+ Split** buttons. + Split opens the add form in split-only mode.
- Group cards: initial, name, member names, total spent, and "Owed to you +₹x", "You owe -₹x" or "Settled up".
- Empty: "No groups yet" and **Create your first group**.

**Create group** (`AddGroupModal.tsx`): name (required), description, friends to add. You are always included. Web's colour picker is not saved on the server, so leave it out. Without friends, link to the Friends tab.

### Group detail

Reference: `components/split/GroupDetailView.tsx`

1. Header: name, member count, **Add Member**, and a menu with **Leave group** (everyone) and **Delete group** (admins).
2. **Add Expense** and **Settle Up** buttons.
3. Balances card:
   - **Simplify debts** switch with an info button. On: "balances are netted across the whole group, so everyone makes the fewest possible payments. You may pay someone who didn't share that expense with you." Off: "each person settles only with the people they actually shared expenses with."
   - One row per debt: "You owe Bilal ₹33.33". If it involves you, a button **Pay ₹33.33** or **Record payment received** opens Settle Up already filled in.
   - No debts: "Everyone is all settled up in this group!"
   - A chip per member with their balance.
4. Expenses, newest first: icon, title, "Asha paid ₹100", date, and on the right:

| Case | Text |
|---|---|
| I paid, others still owe | you lent ₹x (unpaid shares only) |
| I paid, all shares paid | all settled |
| Someone else paid, I share it | you owe ₹x, or settled |
| Not part of it | not involved |
| No splits | you paid ₹x, or not split |
| Settlement | you paid / you received / payment |

**Simplify switch:** change it at once, block further taps, and call the toggle **once**. On a clear server error, switch back. After a timeout, reload from the server, because the toggle may have worked.

**Delete group:** warn that its expenses are kept as non-group expenses and that this cannot be undone.

**Leave group:** show the server message if the balance is not zero. After leaving, go back to the list.

**Settle Up** (`SettleUpModal.tsx`): payer, recipient (cannot be the same person), amount, presets 100 / 250 / 500 / 1000 / 2000 / 5000. State clearly that this **only records** a payment made elsewhere; no money moves.

### Split expense detail

Reference: `pages/SplitExpenseDetail.tsx`

- Title, amount, date, group, and a summary chip: "You lent ₹x", "You owe ₹x", "Everyone settled", "Your share is settled", "Not split" or "You are not involved".
- **Paid by** card.
- **Split between (n):** each person with their **real** share and "Paid · own share", "Settled" or "Owes Asha".
- **Settle my share** on your own unpaid share. **Mark as received** on others' unpaid shares when you paid. Confirm first; it cannot be undone.
- Settlements show "Paid to" and have no settle buttons.
- **Delete** with confirmation: "This action is permanent and will recalculate balances for everyone."

Opened directly and not loaded yet: load the overview first, then show "Expense not found" if it is really missing.

Done when: an unequal split shows correct shares in the list, detail and balances, and two phones in the same group show the same debts.

## Friends

Reference: `pages/Friends.tsx`, with the pending list corrected

- **Add friend:** one field "Email or username" and a send button. Clear it only after success: "Friend request sent to …".
- Tabs: **Friends (n)** and **Pending (n)**. The number on Pending counts incoming requests only.
- Friends: initials, name, @username.
- Pending has two sections:
  - **Received:** sender's name, **Accept**, **Reject**.
  - **Sent:** receiver's name, "Awaiting response", no buttons.
- Empty: "No friends added yet. Invite someone with their email or username above!"
- After accepting: "You and Bilal can now split expenses together".

Done when: a request sent from phone A appears on phone B without refreshing, and the sender never sees Accept on their own request.

## Analytics

Reference: `pages/Stats.tsx`, `components/charts/`

Tabs: **Overview, Trends, Budget, History**.

| Tab | Content | Source |
|---|---|---|
| Overview | Month switcher; Spent, Income, Saved cards; "What stands out"; category donut; this month vs last month by category | Feed |
| Trends | Month switcher; 6 months of income, expense and savings; day by day with running total; weekday average | Feed |
| Budget | Budget progress, left, safe per day, days left, projection, burn chart. No budget: link to `/budget` | Feed and budgets |
| History | 3 / 6 / 12 months; total spent; monthly personal + shared bars with a "Paid for others" line; by category; your share vs group total | `/dashboard/analytics` |

Each chart has a title, a one-line explanation, an empty text, tooltips on touch and a screen-reader summary. Higher spending is shown as bad (red), higher income as good (green).

Done when: "Spent" for a month is the same on Home, Overview and History.

## Profile

Reference: `pages/Profile.tsx`

- Dark card with initials, name and @username.
- Email and phone ("Not provided" if empty), read-only.
- Shortcuts: Budget settings, Split expenses, Friends, Analytics. **No Finance shortcut.**
- Appearance: System / Light / Dark, remembered on the phone.
- App version.
- **Log out** with confirmation. Returns to Welcome and leaves no data behind.

Leave out web's notifications, Excel and install-guide cards. Do not add an edit-profile screen: the API cannot save it.
