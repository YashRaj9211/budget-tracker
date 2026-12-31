# 04. Domain rules

All of this is pure Dart in `lib/core` and `lib/domain/logic`. Write the tests first. Every amount is integer paise unless stated.

## Money

```dart
/// "100" → 10000, "33.3" → 3330, "33.34" → 3334. Throws FormatException on bad input.
int parsePaise(String value) {
  final m = RegExp(r'^(-?)(\d+)(?:\.(\d+))?$').firstMatch(value.trim());
  if (m == null) throw FormatException('Bad amount', value);
  final fraction = (m[3] ?? '').padRight(2, '0').substring(0, 2);
  final paise = int.parse(m[2]!) * 100 + int.parse(fraction);
  return m[1] == '-' ? -paise : paise;
}

/// 3330 → "33.30". Use for every amount sent to the API.
String toApiAmount(int paise) {
  final abs = paise.abs();
  final sign = paise < 0 ? '-' : '';
  return '$sign${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}';
}
```

Display with Indian grouping (`en_IN`):

| Where | Format | Example |
|---|---|---|
| Lists and details | Up to 2 decimals, none if whole | `₹1,23,456`, `₹33.34` |
| Debts and balances in a group | Always 2 decimals | `₹33.30` |
| Summary cards and charts | Rounded to the rupee | `₹1,235` |
| Chart axes | Short | `₹1.2k`, `₹3.4L`, `₹1.1Cr` |

### Amount field with maths

The field accepts digits, `.`, `+`, `-`, `*`, `/` with normal precedence. Ignore commas, spaces and `₹`. Round the final result to paise. Show the result live as `= ₹165` and replace the text with it on blur. Phone number pads have no maths keys, so show four operator buttons (+ − × ÷) below the field; pressing one replaces an operator already at the end.

| Input | Result |
|---|---|
| `1,200.50` | 1200.50 |
| `120+45*2` | 210 |
| `100-30/3` | 90 |
| `100/3` | 33.33 |
| `120+45+` (unfinished) | 165 |
| empty, `0`, `abc`, `10-20`, `5/0`, `1.2.3`, `+` | Invalid: "Enter an amount more than 0" |

Reference: `web/src/utils/amountExpression.ts`.

## Dates

`CalendarDate` holds year, month and day with no time or timezone.

- **Send:** `DateTime.utc(y, m, d).toIso8601String()`.
- **Read:** `DateTime.parse(s).toUtc()`, then take y/m/d. Never call `toLocal()` on `expenseDate`, `startDate` or `endDate`.
- **Today** is the phone's local date.
- `createdAt` is a real moment: show it with `toLocal()`.
- For differences in days, build both dates with `DateTime.utc` so daylight saving cannot shift the result.

## Home feed

Build feed items from `GET /expenses`, where `me` is the signed-in user ID:

| Expense | In feed | Amount | Extra line |
|---|---|---|---|
| `INCOME` | Yes | `+amount` | – |
| `PERSONAL` | Yes | `-amount` | – |
| `SPLIT`, I paid | Yes | `-myShare` | `Lent ₹(sum of other people's unsettled shares)`, or `Settled` |
| `SPLIT`, someone else paid | Yes | `-myShare` | `You owe`, or `Settled` if my share is paid |
| `SPLIT` with no splits, I paid | Yes | `₹0` | `Not split` |
| Any with `isSettlement` | **No** | – | – |

`myShare` is the amount of the split whose `userId == me`, or 0. **Spending always means my share**, never the full bill. Money lent is not spending.

Group by `expenseDate`, newest day first; within a day sort by `createdAt`, newest first. Each day header shows that day's income and expense totals.

## Split maths

`distribute(total, weights)`: give each person `floor(total * weight / sumOfWeights)`, then hand out the leftover paise one at a time to the largest remainders. Ties go to the earlier person.

Weights can be decimals ("1.5 shares", "33.33%"). Parse them to integers scaled by 100 so the calculation stays in `int`.

| Type | Input per person | Validation message |
|---|---|---|
| `EQUAL` | – | – |
| `EXACT` | Rupees | `Enter an amount for everyone`, `₹10.00 still to assign`, `₹10.00 too much` |
| `PERCENTAGE` | Percent | `Enter a percentage for everyone`, `Percentages add up to 90%. They must add up to 100%.` |
| `SHARES` | Number, default 1 | `Every share must be more than 0` |

Also: `Enter an amount first`, `Choose at least one person`. If any share rounds to 0 paise, show `The amount is too small to split`, because the server rejects zero shares.

**Fill in the last person:** for `EXACT` and `PERCENTAGE`, when there are at least two people and exactly one is blank, that person gets what is left. Show it as the field's placeholder and use it when saving. If nothing is left, do not fill it in. Examples: ₹1,000 with `700` and blank → 300; `33.5`, blank, `33.5` percent → 33.

For each split send `userId`, `amount`, `splitType`, `isPaid` (true **only** for the payer's own share) and `percentage` for `PERCENTAGE`.

| Input | Result |
|---|---|
| `distribute(10000, [1,1,1])` | `[3334, 3333, 3333]` |
| `distribute(1, [1,1,1])` | `[1, 0, 0]` |
| ₹90, shares 1 and 2 | 30.00, 60.00 |
| ₹200, 60% and 40% | 120.00, 80.00 |
| ₹200, 60% and 30% | Error: add up to 90% |
| ₹100, exact 60 and 30 | Error: ₹10.00 still to assign |
| ₹100, exact 60 and 50 | Error: ₹10.00 too much |

## Group balances

Calculate on the phone from `/split/overview`. Positive = the person is owed money; negative = they owe.

```
start every group member at 0
for each expense in the group where type == SPLIT:
  for each split s:
    if s.userId == payer: skip                      // own share cancels out
    if s.isPaid and not expense.isSettlement: skip  // this share was settled on its own
    balance[payer]      += s.amount
    balance[s.userId]   -= s.amount
    owed[s.userId][payer] += s.amount
```

A settlement needs no special case: B pays Asha, so B is the payer and is credited. The balances must always add up to 0; assert this in tests. Someone who left the group can still appear in old expenses: take their name from `splits[].user` or `user`.

### Who pays whom

**Simplify on:** fewest payments across the group. List debtors and creditors, then repeatedly match the first of each for the smaller amount. Order both lists by amount, largest first, then by user ID, so the result is the same on every phone.

**Simplify off:** for each pair, net `owed[a][b]` against `owed[b][a]` and show one debt if the result is not 0.

The switch changes only the suggested payments. Balances stay the same.

| Case | Result |
|---|---|
| Asha pays ₹100 for Asha, B, C equally | Asha +66.66, B −33.33, C −33.33 |
| Asha pays ₹100, exact: Asha 10, B 90 | Asha +90, B −90 |
| A pays 30 for A,B; B pays 30 for B,C; simplify **off** | B→A 15, C→B 15 |
| Same, simplify **on** | C→A 15 |
| A pays 40 for A,B; B pays 10 for A,B; simplify off | B→A 15 |
| You pay 90 for You,A,B; A's share is marked paid | You +30, A 0, B −30 |
| You pay 100 for A only; A settles 100 | Everyone 0, no debts |
| Two members both named Sam | Two separate balances |

**Totals on the Split tab:** take my balance in each group. "You Lent" is the sum of the positive ones, "You Owe" the sum of the negative ones, "Net total" the difference.

**Group "Total spent":** sum of `SPLIT` expenses, **excluding settlements**.

### Two ways to settle

| Action | API | Effect |
|---|---|---|
| **Settle Up** | `POST /expenses` with `isSettlement: true` | Pays down the overall balance |
| **Settle my share / Mark as received** | `PUT /expenses/settle/:splitId` | Closes one share of one expense |

They are independent. If B pays the full debt with Settle Up and then also marks the share as settled, it counts twice. Show this before confirming a single share: "Only do this if it wasn't already covered by Settle Up."

## Budget card

The active budget is the first one in `GET /budgets` where `startDate <= today <= endDate`. "Counted" expenses are feed items of type expense with `includeInBudget != false`, dated inside the budget. Splits count with my share, unless `includeInBudget` is false on my own split.

```
spent           = counted expenses in the range
spentBeforeToday = counted expenses from start to yesterday
daysRemaining   = endDate - today + 1
dailyAllowance  = max(0, (limit - spentBeforeToday) / daysRemaining)
progress        = min(100, round(spent / limit * 100))
over today      = spentToday > (limit - spentBeforeToday) / daysRemaining
```

Example: ₹3,000 for 30 days, today is day 11, ₹1,200 spent before today → ₹1,800 / 20 = **₹90** today. Income never raises the budget.

## Budget analytics

```
totalDays    = end - start + 1
daysElapsed  = clamp(today - start + 1, 0, totalDays)
daysLeft     = totalDays - daysElapsed          // excludes today
remaining    = limit - spent                    // may be negative
average      = spent / daysElapsed
projected    = average * totalDays
safePerDay   = daysLeft > 0 ? max(0, remaining) / daysLeft : 0
status       = spent > limit ? over
             : projected > limit or percentUsed >= 80 ? watch
             : safe
```

Guard every division by zero. The burn chart has one point per day: `ideal = limit / totalDays * dayNumber`; `actual` is the running total, and stops at today.

## Month analytics

All from feed items, so settlements are excluded and splits count as my share.

| Value | Rule |
|---|---|
| Change vs last month | `(current - previous) / previous * 100`; none when previous is 0 |
| Category share | Category / total spending. No category → "Other" |
| Saved | Income − spending |
| Savings rate | Saved / income; `–` when there is no income |
| Daily series | One point per day of the month, with running total |
| Weekday average | Total for that weekday / number of **dates with spending** on it, Monday first |
| Trend | 6 months ending at the selected month, including empty ones |

"What stands out" sentences, in this order:

1. No spending: only "No spending recorded this month yet."
2. vs last month: over +5% "You spent 12% more than last month (₹500 more)."; under −5% the same with "less"; otherwise "Your spending is about the same as last month."
3. "Food is your biggest category: 40% of spending (₹2,000)."
4. The largest category rise that is at least ₹200 and 25%: "Travel is up 60% compared with last month."
5. With at least 3 weekdays of data: "You usually spend the most on Sats (about ₹800 a day)."
6. Saved 20% or more: "You saved 25% of your income this month. Nice." Spent more than income: "You spent ₹900 more than you earned this month."
7. Active budget: over, off pace, or on track with the safe daily amount.

## Category suggestion

While typing a description, suggest a category until the user picks one by hand. Port the keyword groups from `web/src/utils/indianCategoryIcons.tsx` **in the same order** (first match wins), matching whole words and ignoring case. They cover Indian terms such as chai, kirana, auto, bijli and recharge. The same table gives each row its icon and tint.

Match the suggested name to `/categories` ignoring case. If it is missing, use `Other`. Send `categoryId`, never the name.

Never change the category of a saved expense automatically.
