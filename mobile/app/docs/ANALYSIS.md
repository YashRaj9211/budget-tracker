# Phase 1 Analysis: Divvit Budget Tracker (Flutter)

Date: 2026-12-10. Sources checked this session:

| Reference | Access | What was checked |
|---|---|---|
| GitHub repo `YashRaj9211/budget-tracker` (branch `main`, pushed 2026-12-09) | Yes (tarball read) | `backend/` Go routers, handlers, models; `web/src/` React app; `docs/flutter/` (a full Flutter-port spec written by the repo owner) |
| Live site https://dekhkar.prjly.org | Partly | Public screens only: `/auth` (welcome), `/login`, `/signup` at 390 px, light and dark. **Logged-in screens not inspected**: they need a real account on production. |
| Documentation (notionlike) | Yes (via connector) | Project page "Divvit — Budget Tracker & Finance Hub", ticket #31 "Flutter mobile app v1 (BLoC)", "Dark theme (web)" log |

The repo's `docs/flutter/docs/01..07` are copied verbatim into `docs/reference/` and are the detailed spec. The notionlike ticket #31 links the same seven guide pages, so **the documentation and the repo spec are the same content**. This file summarises them, records what was verified, and lists every conflict with `CLAUDE.md`.

Product name: **Divvit** ("budget • track • split"). Currency: INR only.

---

## 1. Confirmed screens and features (v1)

From `docs/reference/01-scope.md` and ticket #31 (confirmed by both):

| Area | Screens / features |
|---|---|
| Auth | Welcome, password login, email-code (OTP) login, sign-up with email code, username availability check, silent token refresh, logout |
| Home | Month switcher, budget card (today's allowance), monthly snapshot (spent, change vs last month, sparkline, top-3 category bar), transactions grouped by day, add / edit / delete, transaction details |
| Add / edit transaction | One bottom sheet: Expense / Income / Split; amount field with maths; category suggestion from description keywords; split summary with group or friends mode and four split methods |
| Budget settings | Create (presets, quick amounts), list (active / upcoming / past), delete. Opened from Home |
| Split | Totals (You Lent / You Owe / Net), groups list, create group, group detail (balances, simplify-debts switch, who-pays-whom, expenses), add member, settle up, leave group, delete group (admin), split expense detail, settle one share |
| Friends | Send request by email or username, friends list, pending (received with Accept/Reject, sent with "Awaiting response") |
| Analytics | Tabs Overview, Trends, Budget, History (History uses `/dashboard/analytics`) |
| Profile | User card, email/phone (read-only), shortcuts, appearance (System/Light/Dark), app version, logout |
| Everywhere | Light and dark theme, live refresh over WebSocket, last-loaded data visible offline |

**Explicitly out of scope** (do not build, stub or link): Finance page (salary, savings, payment methods, overspend), voice entry, Excel import/export, PWA install guides, logo demo, push notifications, editing a split expense, custom categories, payment accounts (Cash/GPay/Card).

The web app has all of the out-of-scope features; they are **not** "missing" from Flutter, they are excluded by the documented scope.

## 2. Navigation flow

Five bottom tabs, in order: **Home, Split, Friends, Analytics, Profile** (floating ink pill bar).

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

`/friends` and `/split/expense/:id` must stay exactly as written (backend notification targets). Start-up: no token → `/welcome`; token → Home immediately, even offline. Redirect after login to the originally requested route.

Add transaction is a bottom sheet (not a route) opened from Home's floating button, Split's "+ Split", and a group's "Add Expense".

## 3. Existing API (verified against Go routers)

- Public base: `{API_URL}/api/_public/v1`; private base: `{API_URL}/api/_private/v1` with `Authorization: Bearer <jwt>`.
- Production `API_URL`: `https://api-dekhkar.prjly.org` (sleeps when idle; first request can take ~1 min).
- WebSocket: `{ws(s)://host}/api/_private/v1/ws`, header auth. Events: `REFETCH_EXPENSES`, `FRIEND_REQUEST_RECEIVED`, `FRIEND_REQUEST_ACCEPTED`, `FRIEND_REQUEST_REJECTED` (no payload).
- Errors: `{"error": "message"}`; unknown routes return plain text. 5xx bodies can contain raw DB text → never show.
- Amounts received as decimal strings (`"33.3"`), sent with two decimals (`"33.30"`); `/dashboard/analytics` returns JSON numbers.
- `expenseDate` sent as `YYYY-MM-DDT00:00:00.000Z`. Budget dates sent `YYYY-MM-DD`, returned as timestamps.
- `null` lists = empty; optional fields often missing.

| Method | Path | Used for |
|---|---|---|
| POST | `/users/login` (public) | Password login. Bad credentials = **400** |
| POST | `/users/request-otp` (public) | Email code for login |
| POST | `/users/verify-otp` (public) | Code login |
| GET | `/users/username-available?username=` (public) | Always 200 `{available, reason?}` |
| POST | `/users/signup/request-otp` (public) | Send sign-up code; 409 username taken |
| POST | `/users/signup` (public) | `name, username, email, password, code, phone?` |
| POST | `/users/refresh` (public) | `{token}` → new token + user |
| GET | `/categories` | Shared categories (`id, name, color, createdAt`) |
| GET | `/expenses` | All my expenses with `splits[].user` (optional `?month=YYYY-MM`) |
| POST | `/expenses` | Create personal / income / split / settlement (201) |
| PUT | `/expenses/:id` | **Full replacement** (personal / income only in v1) |
| DELETE | `/expenses/:id` | Permanent delete |
| PUT | `/expenses/settle/:splitId` | Settle one share, no body, irreversible |
| GET | `/split/overview` | `{groups[], expenses[]}`; main source for Split tab |
| POST | `/groups` | Create (`name, description?, simplifyDebts, memberIds`) → 200 |
| POST | `/groups/:groupId/members/:userId` | Add own accepted friend |
| PUT | `/groups/:groupId/toggle-simplify` | **Flips** value, not idempotent |
| DELETE | `/groups/:groupId/leave` | 400 unless my balance is 0 |
| DELETE | `/groups/:groupId` | Admin only; expenses survive as non-group |
| GET | `/friends` | Accepted friends |
| GET | `/friendships` | All requests; `userId`=receiver, `friendId`=sender |
| POST | `/friendships/send` | `{identifier}` email or username |
| POST | `/friendships/accept/:friendId` / `reject/:friendId` | Pass the **sender's user ID** |
| GET / POST / DELETE | `/budgets`, `/budgets/:id` | POST upserts by client `id` (safe to retry) |
| GET | `/dashboard/analytics?months=1..12` | History tab |

Also present in the backend but **not used** (by documented decision): `PUT /budgets/:budgetId` (exists, undocumented in the guide), `GET /groups`, `GET /groups/:id` (returns synthetic "Simplified Debt" rows), `GET /groups/:id/members`, `DELETE /groups/:id/members/:userId`, `/dashboard`, `/dashboard/expenses`, `/dashboard/graph`, `/dashboard/friends`, all finance / salary / savings / push / voice routes.

Verified in code: `handlers/authz.go:94` `sanitizeExpenseInput` sets `in.ID = ""`, so **the server always assigns expense IDs; a client cannot make an expense create idempotent**. `handlers/budget_handler.go:84-110` keeps a client budget `id` and upserts.

Full request/response JSON samples and server validation rules: `docs/reference/03-api.md`.

## 4. Data models and relationships

- **User** `{id, email, name, username, tag, phone?, avatarUrl?}`. No "get me" endpoint; the user JSON from login/refresh is the only copy.
- **Category** `{id, name, color}`, shared, server-owned.
- **Expense** `{id, amount, currency, description, note?, type: PERSONAL|INCOME|SPLIT, isSettlement, includeInBudget, expenseDate, createdAt, updatedAt, userId (= payer), categoryId?, groupId?, splits[]}`.
- **ExpenseSplit** `{id, expenseId, userId, amount, splitType: EQUAL|EXACT|PERCENTAGE|SHARES, percentage?, isPaid, user{id,name,username}}`.
- **Group** `{id, name, description?, simplifyDebts, createdAt, members[]}`; **GroupMember** `{id, groupId, userId, role: ADMIN|MEMBER, joinedAt, user}`.
- **Friend** `{id, name, username, tag}`; **Friendship** `{id, userId (receiver), friendId (sender), status: PENDING|ACCEPTED, createdAt, user, friend}`.
- **Budget** `{id (client UUID), userId, amount, period: MONTHLY, startDate, endDate}`.
- **Analytics** `{months, trend[], categories[], groups[], comparison}`.

Relationships: Expense 1→N ExpenseSplit; Expense N→1 Category (by id, join client-side); Expense N→0..1 Group (group delete keeps expenses); Group 1→N GroupMember.

## 5. Financial rules (domain layer)

Detailed with test vectors in `docs/reference/04-domain-rules.md`. Key points:

- Money is integer paise. `parsePaise("33.3") = 3330`; send `toApiAmount(3330) = "33.30"`.
- Display with Indian grouping (`₹1,23,456`); 2 decimals for debts, rounded rupees for summaries, short (`₹1.2k`, `₹3.4L`, `₹1.1Cr`) on chart axes.
- Amount field accepts `+ - * /` with precedence; invalid → "Enter an amount more than 0".
- Expense dates are **calendar dates** (UTC midnight, never `toLocal()`); `createdAt` is an instant shown in local time.
- Home feed: spending = **my share**; lent money is not spending; settlements are excluded from the feed and from all spending totals.
- Split maths: `distribute(total, weights)` with largest-remainder; validation messages per method; last blank field auto-filled.
- Group balances computed client-side from `/split/overview` (skip own share; skip paid non-settlement shares); must sum to 0. Simplify on = greedy debtor/creditor matching with deterministic order; off = pairwise netting.
- Budget card: active budget = first with `start <= today <= end`; daily allowance = `max(0, (limit − spentBeforeToday) / daysRemaining)`; income never raises the budget; alert threshold fixed at 80%.
- Budget analytics (status safe / watch / over, projection, burn chart) and month analytics ("What stands out" sentences in fixed order).
- Category suggestion from description keywords (port of `web/src/utils/indianCategoryIcons.tsx`, same order, whole words, case-insensitive); never auto-change a saved expense's category.

## 6. UI design tokens (from `web/src/index.css`, matches `06-design-system.md`)

Colors (light / dark):

| Token | Light | Dark |
|---|---|---|
| canvas | `#D6DDD3` | `#0F120F` |
| surface | `#EEF0EC` | `#181C18` |
| card | `#FFFFFF` | `#212621` |
| ink | `#1E1E1E` | `#0A0C0A` |
| inkSoft | `#2A2A2A` | `#151915` |
| fg | `#1E1E1E` | `#ECEFEA` |
| mint | `#A8F5A2` | `#A8F5A2` |
| mintDeep | `#2E7D32` | `#6FD875` |
| lavender | `#AFA0F8` | `#AFA0F8` |
| lavenderDeep | `#5B47D6` | `#A596F5` |
| text | `#1C1C1C` | `#ECEFEA` |
| textMuted | `#6B706A` | `#9AA096` |
| textOnInk | `#FFFFFF` | `#FFFFFF` |
| textOnInkMuted | `#9A9F98` | `#9A9F98` |
| danger | `#C62828` | `#FF6B6B` |
| dangerSoft | `#FBE3E3` | `#3A1E1E` |
| warningSoft | `#FFF3C4` | `#3A3314` |

Text on mint/lavender is always dark (`#1C1C1C`, muted `#4E544C`). Hatch pattern: 135° lines, `rgba(0,0,0,.4)` 1 px every 5 px (on ink: `rgba(255,255,255,.35)`; dark theme: `rgba(255,255,255,.28)`).

Chart series: income `#8FD1A8`, expense `#F3A6A6`, savings `#7C9CD6`, personal `#8ECAE6`, shared `#B8B5FF`, lent `#B7E4C7`, ideal `#9AA5B1`, over `#F08A8A`. Category fallback palette: `#8ECAE6 #B8B5FF #FFC8DD #B7E4C7 #FFE5A5 #FFB4A2 #A8DADC #CDB4DB #D4E09B #F6BD60`.

Type: **Poppins** (web loads 400 and 500; spec uses 400/500/600). Hero 36/500, detail amount 28–34/600, card amount 22–26/500, screen title 20/500, sheet title 17/500, section 15/500, body 14/400–500, caption 12/400, chip 11/500.

Shape: card radius 28, nested/tile 20, small rows 16, bar 14, sheet top 32, buttons/inputs/chips fully rounded (999). Card padding 16–20, nested 12–16, screen side 12–16, card gap 12, input height 48, touch target 48. No card shadows; soft shadow on the add button and sheets. Bottom bar: floating ink pill, 60 high, 16 from sides, active tab = mint pill with icon + label; ~112 px bottom padding on scroll views.

Icons: web uses **Lucide**. Tabs: Home `house`, Split `sliders`, Friends `user-check`, Analytics `chart-column`, Profile `user`.

Assets: `web/public/budget-tracker-icon.svg` / `.png` (logo, black blob mascot with eyes on light-grey rounded square); `web/public/assets/auth/otp-badge.png`.

Verified visually on the live site (390 px):
- **Welcome (`/auth`)**: mint gradient header with diagonal hatch and a wave bottom edge, logo tile (rounded square, light border, soft shadow), "divvit" bold, "BUDGET • TRACK • SPLIT" letter-spaced caption; white body; "Smart Spending" heading, muted two-line description; ink pill button "CREATE ACCOUNT →", surface pill button "SIGN IN".
- **Login**: short mint wave header with round back button (left) and "divvit" logo pill (right); "Welcome Back!" bold, muted subtitle; labelled pill inputs on surface fill with leading Lucide icons (mail, lock) and eye toggle; full-width ink pill "Sign In →"; footer "Don't have an account? Create Account".
- **Sign-up**: same header; "Welcome!"; Full Name (user icon), Username (sparkles icon, monospace placeholder), Email, Password, Phone Number "(optional)"; ink pill "Continue to Verification →"; footer "Already have an account? Sign In".
- Dark theme of login verified (canvas/card dark, header gradient stays mint).

## 7. Documented requirements (beyond features)

- Decisions D1–D8 in `01-scope.md` (budget settings included; reads cached, writes need connection; categories from server only; no account picker; alert threshold 80%; no device/account analytics switch; split totals count groups only; "Leave group" included).
- Web bugs not to copy (equal-split recomputation, editing splits, pending list labels, non-admin delete, form closing before success, "lent" with nobody selected).
- Never auto-retry a POST that timed out; "We couldn't confirm this was saved" on create timeout.
- Token refresh: one refresh at a time; network/5xx during refresh keeps the session; 400/401 logs out.
- Logout clears socket, cache, secure storage and in-memory state.
- Every data screen: skeleton, empty, full-screen error with Retry only when no data, pull-to-refresh, "Offline · showing saved data" banner.
- Store-release blockers (backend side): no account-deletion endpoint; no privacy policy / support URL.

## 8. Conflicts and gaps between references

Resolution rule from `CLAUDE.md`: website wins for visuals, repo wins for API and logic, documentation adds requirements, `CLAUDE.md` wins for architecture and coding standards.

| # | Conflict | Sources | Status |
|---|---|---|---|
| **C1** | **Offline writes.** `CLAUDE.md` requires write-locally-as-pending + `SyncQueue` + push on reconnect. Repo/docs (D2, AGENTS rule 7) say writes need a connection and must not be queued, because `POST /expenses` has no idempotency (verified: server discards client IDs) and a lost response would create a duplicate when the queue retries. | CLAUDE.md vs repo logic | **Decided 2026-12-10**: full offline queue with duplicate protection (see §11). Server change drafted, **not applied**, awaiting approval |
| C2 | Repo docs use `Cubit` for theme/forms; `CLAUDE.md` forbids Cubit. | Architecture | Resolved: BLoC only (`CLAUDE.md`) |
| C3 | Repo docs use `json_serializable`; `CLAUDE.md` forbids it. | Architecture | Resolved: manual `fromJson`/`toJson` |
| C4 | Repo docs require unit/bloc/widget tests (`bloc_test`, `mocktail`); `CLAUDE.md` forbids tests. | Standards | Resolved: no tests in the project. Domain test vectors will be checked with a throwaway script outside the project and recorded in PROGRESS.md |
| C5 | Repo docs cache snapshots as JSON files and keep theme / last split choice in `shared_preferences`; `CLAUDE.md` mandates Drift. | Architecture | Resolved: Drift tables for cache and settings; no `shared_preferences` |
| C6 | Repo docs folder layout (`app/`, top-level `domain/`, `data/`) vs `CLAUDE.md` feature-first layout. | Architecture | Resolved: `CLAUDE.md` layout; pure money/date/split logic in `core/` domain utilities or the owning feature's `domain/` |
| C7 | `CLAUDE.md` "store dates in UTC, show in local time" vs repo "expense/budget dates are calendar dates, never `toLocal()`". | Logic | Resolved per repo: calendar dates stored as UTC midnight and displayed as the same calendar date; real instants (`createdAt`, `updatedAt`) shown in local time. Not a contradiction once applied this way |
| C8 | Website bottom bar: Home, Finance, Split + "+" menu (Friends, Analytics, Profile). Docs: five tabs Home, Split, Friends, Analytics, Profile (Finance excluded). | Website vs docs | Following docs (explicit mobile decision); styling follows the website's pill bar |
| C9 | Web routes `/auth` (welcome) and `/stats`; docs use `/welcome` and `/analytics`. | Website vs docs | Following docs' route names; visuals from web pages |
| C10 | Icons: docs suggest the `lucide_icons_flutter` package; `CLAUDE.md` says SVGs via `flutter_svg` + `AppAssets` and lists no icon package. | Stack | Proposed: `lucide_icons_flutter` (same Lucide set as web, not forbidden). Fallback: bundle Lucide SVGs as assets |
| C11 | Live updates need `web_socket_channel`, not in `CLAUDE.md`'s stack list (not forbidden). | Stack | Proposed: add it (documented feature) |
| C12 | Flutter 3.50 deprecates `package:flutter/material.dart` in favour of `package:material_ui/material_ui.dart` (already in pubspec). `CLAUDE.md` forbids deprecated APIs. | SDK | Resolved: import `material_ui` everywhere |
| C13 | Web loads Poppins 400/500 only; docs say 400/500/600; `CLAUDE.md` asks for explicit weights 400/500/600/700. | Visual | Bundle Poppins 400/500/600/700 (OFL) from Google Fonts |
| C14 | `PUT /budgets/:budgetId` exists in the backend but the guide omits it and the screens have no budget edit. | API gap | Not used (no screen needs it) |
| C15 | Package name is `flutter_app`; product is "Divvit". | Naming | Kept as is (renaming needs your approval) |

Gaps that limit verification:
- **G1**: Logged-in pages of the live site cannot be inspected without an account. Visuals for Home, Split, Friends, Analytics, Profile, sheets and dialogs will come from the web source (`web/src` components + Tailwind classes) unless someone signs in on the browser pane.
- **G2**: No Go, PostgreSQL or Docker on this machine, so the local backend with seed data (`alice@demo.com` etc.) cannot run here. The guide forbids creating test data on production. End-to-end API checks need a local backend or a read-only production account.
- **G3**: No Android emulator / iOS simulator running; only Chrome/Edge devices. Visual comparisons of the Flutter UI need an emulator (or Chrome as a rough proxy; `flutter_secure_storage` and Drift work on web with extra setup).

## 9. Proposed architecture, route map and Drift schema

### Architecture

Per `CLAUDE.md` §5. Features: `auth`, `home` (feed, budget card, snapshot, transaction details), `transaction_form`, `budget`, `split`, `friends`, `analytics`, `profile`, `settings` (theme). Shared domain rules that several features use (Money, CalendarDate, amount expression, feed mapping, split maths, balances, budget maths) live in `lib/core/domain/` as pure Dart (no Flutter/Dio/Drift imports) so features do not depend on each other.

Session: `AuthBloc` app-wide; token + user JSON in `flutter_secure_storage`; Dio `AuthInterceptor` with single-flight refresh; `go_router` `redirect` + `refreshListenable` driven by the auth stream.

Shared data: `ExpenseRepository` (feed + split overview) and `GroupRepository` refresh both after any expense write; BLoCs subscribe to Drift `watch()` streams, so Home, Split and Analytics update together. WebSocket `REFETCH_*` events trigger repository refreshes (debounced 500 ms).

### Route map (`AppRouter` constants)

`welcome /welcome`, `login /login`, `signup /signup`, `otp /otp`, shell (`StatefulShellRoute.indexedStack`): `home /`, `split /split`, `friends /friends`, `analytics /analytics`, `profile /profile`; full-screen: `transactionDetails /transaction/:id`, `budget /budget`, `groupDetail /split/group/:id`, `splitExpenseDetail /split/expense/:id`; `errorBuilder` → not-found page.

### Drift schema (v1)

Expenses and groups created on the phone get a local ID `local-<uuid>` plus a nullable unique `serverId`; rows loaded from the server use the server ID for both. Budgets use their client UUID for both (the server keeps it). `syncStatus` values: `synced`, `pendingCreate`, `pendingUpdate`, `pendingDelete`, `failed`, `conflict`. Money is `amountMinor` (int paise) + `currencyCode`. Dates: `expenseDate`, `startDate`, `endDate` stored as UTC midnight `DateTime`.

| Table | Columns (key ones) | Notes |
|---|---|---|
| `categories` | id PK, name, colorHex | Refreshed from `/categories` |
| `expenses` | id PK, amountMinor, currencyCode, description, note?, type (textEnum), isSettlement, includeInBudget, expenseDate, createdAt, updatedAt, payerUserId, payerName?, categoryId?, groupId?, syncStatus, isDeleted | Indexes on expenseDate, groupId. No FK to groups (expenses outlive groups) |
| `expense_splits` | id PK, expenseId FK→expenses (cascade), userId, userName, username, amountMinor, splitType (textEnum), percentageBasisPoints?, isPaid | Index on expenseId, userId |
| `split_groups` | id PK, name, description?, simplifyDebts, createdAt | From `/split/overview` |
| `group_members` | id PK, groupId FK→split_groups (cascade), userId, role, joinedAt, userName, username | Unique (groupId, userId) |
| `friends` | userId PK, name, username, tag | |
| `friendships` | id PK, receiverId, senderId, status, createdAt, receiverName, receiverUsername, senderName, senderUsername | Other users' email/phone never stored |
| `budgets` | id PK (client UUID), amountMinor, currencyCode, period, startDate, endDate, updatedAt, syncStatus, isDeleted | |
| `app_settings` | key PK, value | Theme mode, last split choice |
| `sync_queue` | id PK autoinc, entityType, entityId, operation, payloadJson, baseUpdatedAt?, createdAt, attemptCount, outcomeUnknown, nextAttemptAt?, lastError? | One row per pending write, processed strictly in order (§11). `outcomeUnknown` marks a create whose last attempt timed out or lost its response |

`schemaVersion = 1`, `MigrationStrategy` with `onCreate`, step-by-step `onUpgrade`, `beforeOpen` enabling `PRAGMA foreign_keys = ON`. Logout deletes all rows in one transaction.

## 10. Screen-by-screen plan

Order follows the guide's milestones, adapted to `CLAUDE.md` (no tests):

1. **Foundation**: pubspec, analysis options, constants (AppColors light/dark, AppSize, AppFontStyles, AppAssets), Poppins + logo assets, AppTheme (light/dark), l10n + `context.l10n`, Dio client + interceptors + exception mapping, Drift DB + DAOs, `injection_container`, `AppRouter` with 5-tab shell, Common components (`CommonAppBar`, `CommonButton`, `CommonTextField`, `CommonAmountField`, `CommonCard`, `CommonChip`, `CommonSegmentedTabs`, `CommonBottomSheet`, `CommonConfirmationDialog`, `CommonProgressBar`, `CommonAvatar`, `CommonMonthSwitcher`, `CommonEmptyView`, `CommonErrorView`, `CommonOfflineBanner`, `CommonSkeleton`, `CommonCircularProgressIndicator`, `CommonSnackbar`, `CommonBottomNav`). Done when: 5 empty tabs in both themes and `GET /ping` works.
2. **Core domain**: Money, CalendarDate, amount expression, split maths, balances/debts, feed mapping, budget maths, analytics, category suggestion; checked against every vector in `04-domain-rules.md` with a scratch script.
3. **Auth**: welcome, login (password + code), sign-up, OTP; session restore, refresh, logout.
4. **Home + Transaction details + Add/Edit sheet (personal/income) + Budget settings**.
5. **Friends**.
6. **Split**: groups, create group, group detail, add split (all methods), settle up, expense detail, settle share, leave/delete.
7. **Live updates + offline banner**.
8. **Analytics + Profile**.
9. **Quality pass**: widths 320–430, text scale 1.3, semantics, README.

Other decisions from 2026-12-10: icons via `lucide_icons_flutter` (C10); logged-in screens are compared against the live site after the product owner signs in on the browser pane (G1). Claude only reads those pages and creates or changes no data.

## 11. Offline sync decision (C1)

Product-owner decision: every write is saved to Drift first as pending, shown immediately with a "pending sync" marker, added to one `sync_queue` table, and pushed by one sync service **one item at a time, in order**, stopping on failure with backoff. A 4xx marks the item failed; the user can edit or discard it. Never show a pending item as confirmed.

### Decision 2026-12-10: client-side fallback, no server change

The product owner chose the **client-side fallback** (below, "Fallback if the server change is not merged"). The backend is not changed and the patch stays in `docs/backend/` for reference only. Consequences for the app:
- Expenses and groups created on the phone get a **local ID** (`local-<uuid>`) and a nullable unique `serverId`, filled in when the create syncs. Queued items that reference a local ID (split in a new group, settle a share of a new expense, add member to a new group, delete a new expense) are rewritten to the server ID before they are sent.
- A create is re-sent only after the duplicate check has found no match, and only if its last attempt had an unknown outcome (`outcomeUnknown`). A create that was never sent is sent normally.
- Budgets keep their client UUID (the server upserts by it), so they need no check.
- Known risk accepted: the check can match a genuine identical record created in the same window and drop the queued one.

### Server change (step 1): drafted, not applied (not used)

Patch: `docs/backend/client-id-idempotency.patch` (against `YashRaj9211/budget-tracker@main`, 2026-12-09).

- `POST /expenses` keeps a client `id` of the form `expense-<uuid>` (the server's own ID shape, 44 chars, fits `varchar(50)`). A repeat with the same `id` returns **200** with the saved expense and sends no WebSocket events or push notifications. **409** if the `id` belongs to an expense the caller cannot see, **410** if it is marked deleted. Any other `id` value is ignored, exactly as today.
- `POST /groups` gets the same treatment for `group-<uuid>` (groups have the same duplicate problem and the offline queue creates them too). Members can only see the group if they are in it; others get 409.
- Concurrent duplicates: if the insert fails, the handler re-reads the id and answers as a repeat, so a race returns 200 instead of 500.
- Adds `TestRepeatedCreateWithClientID` and updates the Bruno notes and `03-api.md`.

Why it is small and safe:
- 3 handler files, about 110 added lines, no existing lines removed apart from 3 documentation lines. No migration and no new dependency (`github.com/google/uuid` is already a direct dependency).
- Backward compatible: the web client never sends `id` on expense or group creates (`web/src/stores/splitStore.ts:423`, `syncService.ts`), so web behaviour is unchanged. Bruno samples show `id` only in responses.
- The replay check runs before validation, so a repeat returns the stored record even if, say, a category was deleted since. Visibility uses the existing `canModifyExpense` / `isGroupMember` rules, so nothing leaks to other users.
- **Not compiled or run**: Go is not installed on this machine. Run `go test ./...` in `backend/` before merging.

Residual server-side risks:
- Deletes are hard deletes (`DeletedAt` is a plain `*time.Time`, not `gorm.DeletedAt`). If a create succeeds, its response is lost, someone deletes the expense, and only then the queue repeats the create, the expense is created again. Needs a lost response and a delete within the retry window. Fully closing it needs a tombstone table.
- The 410 branch only fires for rows whose `deleted_at` was set by something other than `DELETE /expenses/:id`.

### Action-by-action safety (with the server change applied)

| Action | Repeat behaviour | Offline-safe? |
|---|---|---|
| Expense / income / split / settle-up create | Client `expense-<uuid>`; repeat → 200 | Yes |
| Group create | Client `group-<uuid>`; repeat → 200 | Yes |
| Budget create | Server already upserts by client `id` | Yes |
| Budget delete | Always 200 | Yes |
| Expense delete | Repeat → 404, treated as done | Yes |
| Settle one share `PUT /expenses/settle/:splitId` | Sets `is_paid = true` again → 200 | Yes. For an expense created offline, the split ID is resolved after its create by `(expenseId, userId)`, which the server keeps unique (`idx_expense_user`) |
| Add group member | Repeat → 400 "already a member", treated as done | Yes |
| Delete group | Repeat → 403 (admin row gone), ambiguous; sync re-reads `/split/overview` and treats "group gone" as done | Yes, with that check |
| Friend request send | Repeat → 409, treated as done | Yes, but who the identifier belongs to is unknown until it syncs |
| Friend accept / reject | Repeat → 404; sync re-reads `/friendships` | Yes, with that check |
| Expense edit (`PUT`, full replacement) | Idempotent, no duplicates | **Partly**: the server ignores `updatedAt`, so a queued edit can overwrite a newer edit made on another device. Mitigation: before sending, compare the server's `updatedAt` with the one the edit was based on; if newer, mark the item as a conflict and ask the user |
| Toggle simplify debts | Queued as the **target value**; sync reads the current value and sends the toggle only if it differs | **Partly**: another member can toggle between the read and the toggle. Fully safe only with a "set value" endpoint (backend gap) |
| Leave group | Server checks the balance **at sync time** | **Partly**: no duplicate risk, but it can be rejected later ("unsettled debts"). The group stays visible as "Leaving…" until it syncs |
| Group-scoped or friend-scoped splits | Server checks membership and friendship at sync time | Yes, but can fail late with a 4xx; the user then edits or discards |
| Login, sign-up, codes, refresh, username check | Need the server | **No**: online only |

### Fallback if the server change is not merged (step 2)

For a create whose earlier attempt timed out or lost its response (never for one that was never sent), fetch `/expenses` and look for a record with the same amount, payer, description, `expenseDate` and group, created after the first attempt and not already linked to another local record. This **can wrongly match a genuine second identical expense** (two ₹20 chais on the same day) and silently drop it, so the server change is strongly preferred. The same applies to groups (same name and member set, created by me after the first attempt).
