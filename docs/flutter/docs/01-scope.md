# 01. Scope

## Ships in v1

| Area | Includes |
|---|---|
| Auth | Welcome, password login, email-code login, sign-up with email code, silent session refresh, logout |
| Home | Month switcher, budget card, monthly snapshot, transactions by day, add / edit / delete, transaction details |
| Budget settings | Create, list, delete budgets. Opened from Home, not a tab |
| Split | Groups, group detail, balances, add group expense, settle up, expense detail, settle one share, simplify-debts switch, add members |
| Friends | Add by email or username, accept, reject, friends list, pending list |
| Analytics | This month, trends, budget, and account-wide history |
| Profile | User info, shortcuts, theme, logout |
| Everywhere | Light and dark theme, live refresh over WebSocket, last-loaded data visible offline |

## Not in v1

Do not build these, stub them, or link to them:

- **Finance page** (`/hub`, `/finance`, `/money` on web): overview, salary, savings accounts, payment methods, overspend tracker. Do not call `/salary`, `/savings-accounts`, `/finance-summary` or `/finance/overview`.
- Voice entry, Excel import/export, PWA install guides, logo demo.
- Push notifications (needs backend work, see `07-build-plan.md`).
- Creating or editing while offline.
- Editing a split expense. Web cannot do it either: delete and add again.
- Custom categories and payment accounts (Cash / GPay / Card). On web these live only in the browser and the API has no field for them.

## Navigation

Five bottom tabs, in this order: **Home, Split, Friends, Analytics, Profile**. Web's bar has Home, Finance, Split and a "+" menu; with Finance gone, everything fits in the bar and the menu is not needed.

| Route | Screen | Bottom bar |
|---|---|---|
| `/welcome`, `/login`, `/signup`, `/otp` | Auth | No |
| `/` | Home | Yes |
| `/transaction/:id` | Transaction details | No |
| `/budget` | Budget settings | No |
| `/split` | Groups | Yes |
| `/split/group/:id` | Group detail | No |
| `/split/expense/:id` | Split expense detail | No |
| `/friends` | Friends | Yes |
| `/analytics` | Analytics | Yes |
| `/profile` | Profile | Yes |

Keep `/friends` and `/split/expense/:id` exactly as written: the backend already uses them as notification targets.

## Decisions made for v1

These are defaults chosen where web behaviour does not carry over. The product owner can change them.

| # | Decision | Why |
|---|---|---|
| D1 | Budget settings is included | The Home budget card is useless without a way to create a budget |
| D2 | Reads are cached, writes need a connection | The server cannot detect a repeated create, so an offline queue could duplicate expenses |
| D3 | Categories come only from `GET /categories` | There is no endpoint to create one |
| D4 | No account picker and no "Accounts" chart | The API does not store it |
| D5 | Budget alert threshold is fixed at 80% | The server accepts `alertThreshold` but does not save it |
| D6 | Analytics has no "This device / My account" switch | Mobile has one data source, the server |
| D7 | Split totals count groups only, like web | Non-group splits still appear on Home and open in expense detail |
| D8 | "Leave group" is included, though web has no button for it | Only admins can delete a group, so other members need a way out |

## Web bugs: do not copy

The web app is the visual reference, not a correct reference for everything. The first two rows were fixed in the web code in December 2026, but older checkouts and deployed versions may still have them.

| Web behaviour | Do this instead |
|---|---|
| Split detail, group list and group balances recompute every share as an equal split, so amount / percent / shares splits show wrong numbers | Use `splits[].amount` |
| Editing a non-group split from Home rewrites it as a personal expense and drops the splits | Never offer Edit on a `SPLIT` expense |
| Friends → Pending shows Accept and Reject on requests **you sent**, and labels them with your own name | Separate incoming from outgoing (see `05-screens.md`) |
| Deleting a group as a non-admin hides it locally although the server refused | Show Delete to admins only, and surface the server error |
| The add form closes before the server answers, and failed creates can be queued and sent again | Close the form only after success; otherwise keep it open and show the error |
| A group expense with nobody selected shows the full amount as "lent" | Show "Not split"; lent is 0 |
