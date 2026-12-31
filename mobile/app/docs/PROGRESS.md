# Progress

Spec: `docs/ANALYSIS.md` (summary, conflicts, offline-sync design in §11) and `docs/reference/01..07` (repo guide, verbatim). `CLAUDE.md` wins for architecture and coding standards.

## Done
- Phase 1 analysis (`docs/ANALYSIS.md`).
- C1 decided: full offline queue with duplicate protection, **client-side fallback** (the backend patch is not applied). Expenses and groups created on the phone get `local-<uuid>` IDs mapped to server IDs after sync; a create whose result is unknown is re-sent only after a duplicate check finds nothing (ANALYSIS.md §11). `docs/backend/client-id-idempotency.patch` is kept for reference only.
- C10 decided: `lucide_icons_flutter`. G1 decided: product owner signs in on the browser pane for logged-in screen comparisons.
- **Foundation (M0)**: pubspec, analysis options, Poppins + logo assets, `AppColors` / `AppSize` / `AppFontStyles` / `AppAssets` / `AppDurations` / `AppConfig` / `ApiEndpoints`, light + dark `AppTheme` with `AppThemeColors` (`context.colors`), gen-l10n (`context.l10n`), typed exceptions → failures → `Result`, Dio client (auth interceptor with single-flight token refresh, GET-only retry, debug-only logging, HTTPS check in release), Drift `AppDatabase` (schema v1, `app_settings` table), GetIt `sl`, go_router with a 5-tab `StatefulShellRoute`, auth redirect, not-found page.
- Common components: `CommonButton`, `CommonTextField`, `CommonErrorBanner`, `CommonAppLogo`, `CommonCircularProgressIndicator`, `CommonCard`, `CommonChip`, `CommonSnackbar`, `CommonEmptyView`, `CommonHatchPattern`, `CommonBottomNav`.
- **Auth feature**: Welcome, Login (password or emailed code, resend countdown, "forgot password" switch after a failed password), Sign-up (live username check with debounce + cancel, username suggested from the name, code step, 409 → back to the username field). Session saved in secure storage; app opens Home directly when a session is saved; session-expiry snackbar.
- **Settings**: theme preference (system / light / dark) stored in Drift, applied app-wide.
- **Profile tab**: account card, email/phone, shortcuts (Split, Friends, Analytics), appearance, log-out with inline confirmation.
- `dart format .` clean; `flutter analyze`: no issues; `flutter build web` succeeds (compile check only).
- **Web parity pass (2026-12-12)**: Split, Analytics, Friends, Profile, Budget settings and both details pages ported from `web/src` (see the last change log entry).

## In progress
- Nothing half-done. Home, Split, Friends and Analytics tabs show a temporary "not built yet" page (`core/routing/unbuilt_tab_page.dart`, to be deleted when the last tab is built).

## Next
1. Core domain logic (money, dates, split maths, balances, budget, analytics, category suggestion), checked against the `docs/reference/04-domain-rules.md` vectors.
2. Sync service + `sync_queue` table (ANALYSIS.md §11); re-add `connectivity_plus` then.
3. Home/Budget → Friends → Split → Live updates → Analytics → Quality pass + README.
4. Visual comparison of the auth and Profile screens against the website (see known issues).

## Deviations from the website (recorded, not silent)
- The code step is part of the Login and Sign-up pages (as on the web), so there is no `/otp` route (ANALYSIS.md §2 lists one).
- Inputs and buttons are 48 px tall (web 44/46) and small text links, the back button and theme options have 48 px tap areas, for touch targets.
- Lucide icons use the package's stroke 2 (web 1.5–1.75). Poppins 600/700 are real font weights (web synthesizes bold).
- Focused field: 2 px mint border; the fill stays `surface` (web also switches the fill to `card`).
- Bottom bar: five tabs per C8 (the website shows Home, Split, Analytics + a "+" menu).
- Profile: "Budget settings" shortcut added once `/budget` exists; Finance, notifications, Excel and install cards are out of scope; app version not shown (needs `package_info_plus`, not added).
- Form BLoCs (login, sign-up) use a form status enum (`initial, submitting, failure`) instead of `initial, loading, loaded, empty, failure`: success is the saved session, which moves the router.
- Strings the website does not have, written for the app: "Please enter your password", "Enter the 6-digit code", network / timeout / server / storage / session-expired messages, "This screen is not built yet.", the not-found page texts, show/hide password and code-field accessibility labels. 4xx messages from the server are shown as sent (the web does the same); 5xx and unexpected errors always show a generic message.

## Known issues / open questions
- **Visuals unverified.** The browser pane refused to open the local web preview (`localhost`), and there is no Android emulator / iOS simulator here (G3). Nothing in the app has been compared with the website yet.
- **Auth not exercised against the API.** No test account, and the guide forbids test data on production (G2). Login, sign-up and token refresh are untested end to end.
- Drift on web needs `DriftWebOptions` (sqlite3.wasm + worker); not set up, so the theme preference does not persist in a web build. Mobile is the target; the database now opens lazily so this only affects the theme stream.
- `test/widget_test.dart` (Flutter template) is still present: deleting it was blocked by this session's permission check. It is excluded from analysis; delete it yourself when convenient.
- `app_imports.dart` (barrel) not created yet: it would have no users at this point.
- This `build_runner` version ignores `--delete-conflicting-outputs` (warning only); the CLAUDE.md command still works.
- Residual offline-sync risks with the client-side fallback: a genuine identical expense created in the same window can be dropped; expense edit can overwrite a newer edit (mitigated by an `updatedAt` check); toggle-simplify race; leave-group can fail at sync time (ANALYSIS.md §11).
- Store blockers (backend): no account-deletion endpoint; no privacy policy / support URL.

## Change log

### 2026-12-10
- Created `docs/ANALYSIS.md`: Phase 1 analysis report (features, routes, API, models, financial rules, tokens, conflicts, schema, plan).
- Created `docs/PROGRESS.md`: progress tracking and change log, required by `CLAUDE.md`.
- Created `docs/reference/01-scope.md` … `07-build-plan.md`: verbatim copies of the repo's `docs/flutter/docs/` so the spec is available offline.
- Modified `docs/ANALYSIS.md`: recorded the C1 decision, the offline action-safety table (§11), and the C10/G1 decisions; updated the Drift ID and `sync_queue` design to match.
- Created `docs/backend/client-id-idempotency.patch`: proposed backend change so repeated expense/group creates with a client ID are not saved twice (for review; not applied).
- Modified `docs/ANALYSIS.md`: C1 marked decided with the client-side fallback; local `local-<uuid>` IDs + `serverId`.

### 2026-12-10 (foundation, auth, profile)
Modified:
- `pubspec.yaml`: app description; dependencies for the chosen stack (material_ui, flutter_bloc, bloc, bloc_concurrency, equatable, get_it, go_router, dio, drift, drift_flutter, flutter_secure_storage, flutter_svg, intl, lucide_icons_flutter, flutter_localizations; dev: drift_dev, build_runner, flutter_lints); removed cupertino_icons, flutter_test, path_provider; Poppins fonts, images folder, `generate: true`.
- `analysis_options.yaml`: stricter lints (package imports, no print, const/final, trailing commas, unawaited futures, closed sinks); excluded generated files and the template `test/` folder.
- `lib/main.dart`: replaced the Flutter counter template with the real entry point (global error handlers, HTTPS check, DI, saved session, `App`).

Created (config and assets):
- `l10n.yaml`: gen-l10n settings (output in `lib/l10n/generated`).
- `lib/l10n/app_en.arb`: all English strings for auth, tabs, profile, errors.
- `assets/fonts/Poppins-{Regular,Medium,SemiBold,Bold}.ttf`, `assets/fonts/OFL.txt`: the website's font (google/fonts) and its licence.
- `assets/images/logo.svg`: the website logo (`web/public/budget-tracker-icon.svg`).
- `.claude/launch.json`: web preview launch configuration (`flutter run -d web-server`).

Created (core):
- `lib/core/constants/app_colors.dart`, `app_size.dart`, `app_font_styles.dart`, `app_assets.dart`, `app_durations.dart`, `app_config.dart`, `api_endpoints.dart`: design tokens from the website CSS, timings, API base URL and auth endpoints.
- `lib/core/theme/app_theme.dart`, `app_theme_colors.dart`: light and dark themes, semantic color tokens.
- `lib/core/extensions/context_extensions.dart`: `context.l10n`, `context.colors`.
- `lib/core/extensions/failure_message_extension.dart`: localized text for each failure.
- `lib/core/error/exceptions.dart`, `failures.dart`, `result.dart`, `failure_mapper.dart`: typed errors and the `Result` type.
- `lib/core/network/dio_client.dart`, `auth_interceptor.dart`, `retry_interceptor.dart`, `logging_interceptor.dart`, `dio_exception_mapper.dart`, `session_storage.dart`: API client, token handling, error mapping.
- `lib/core/utils/app_logger.dart`: debug-only logger (no tokens or amounts).
- `lib/core/database/app_database.dart`, `tables/app_settings_table.dart`, `daos/app_settings_dao.dart` (+ generated `*.g.dart`): Drift database, key/value settings.
- `lib/core/routing/app_router.dart`, `app_tab.dart`, `main_shell.dart`, `go_router_refresh_stream.dart`, `not_found_page.dart`, `unbuilt_tab_page.dart`: routes, auth redirect, tab shell, fallback page, temporary tab page.
- `lib/injection_container.dart`: GetIt registrations.
- `lib/app.dart`: root widget (app-wide BLoCs, theme mode, router, session-expiry message).

Created (common components):
- `lib/common_components/common_button.dart`, `common_text_field.dart`, `common_error_banner.dart`, `common_app_logo.dart`, `common_circular_progress_indicator.dart`, `common_card.dart`, `common_chip.dart`, `common_snackbar.dart`, `common_empty_view.dart`, `common_hatch_pattern.dart`, `common_bottom_nav.dart`: shared widgets matching the website's Button, Input, Card, Chip, BottomNav and hatch texture.

Created (features):
- `lib/features/settings/**` (entity, repository, local data source, two use cases, ThemeBloc): theme preference saved in Drift.
- `lib/features/auth/domain/**` (entities, repository interface, validator, nine use cases): auth rules and flows.
- `lib/features/auth/data/**` (models, remote + local data sources, repository): real `/users/*` endpoints and secure session storage.
- `lib/features/auth/presentation/bloc/**` (AuthBloc, LoginBloc, SignupBloc, shared form enums): auth state.
- `lib/features/auth/presentation/pages/welcome_page.dart`, `login_page.dart`, `signup_page.dart`: auth screens.
- `lib/features/auth/presentation/widgets/auth_form_layout.dart`, `auth_wave.dart`, `auth_text_action.dart`, `verification_code_input.dart`, `verification_code_step.dart`: auth screen parts.
- `lib/features/profile/presentation/pages/profile_page.dart` and `widgets/profile_{hero,contact,appearance,logout}_card.dart`, `profile_shortcuts.dart`: Profile tab.

Deleted: none (`test/widget_test.dart` deletion was blocked, see known issues).

Checks run: `flutter gen-l10n` OK; `dart run build_runner build` OK; `dart format .` OK; `flutter analyze`: no issues found; `flutter build web`: built `build/web`.

## Change log — 2026-12-10 (Home, in progress; stopped at usage limit)

State (2026-12-11): `dart analyze lib` reports no issues. Home is wired into the router and DI. Not run on a device; not compared with the website.
Also created: features/transactions (TransactionFormBloc + add/edit sheet for Expense/Income). Split mode in the sheet, transaction details, and budget settings are NOT built yet; the details route constants exist but no routes are registered, so tapping a row will hit the fallback page.

Created:
- core/domain/* (money, calendar_date, amount_expression, category_rules/suggestion, split_math, group_balances, feed, budget_math, month_analytics, entities/*): pure domain rules, checked by a 45-vector scratch script.
- core/database tables + DAOs, core/sync/*, core/network/network_info.dart, live_updates_client.dart, core/utils/json_reader.dart: offline-first storage and sync queue.
- features/ledger, features/budget, features/friends (domain + data), features/data_sync (domain, data, bloc): repositories, sync handlers, live updates.
- core/utils/money_format.dart, date_format.dart, stream_combine.dart: display formatting, combining Drift streams.
- common_components: common_icon_button, common_month_switcher, common_progress_bar, common_skeleton, common_error_view, common_segmented_tabs, common_avatar, common_confirmation_dialog, common_bottom_sheet, common_category_icon, common_offline_banner.
- features/home: domain/entities/home_data.dart, home_overview.dart; usecases/watch_home_data_use_case.dart, refresh_home_use_case.dart; presentation/bloc/home_bloc|event|state.dart; widgets/home_budget_card, home_snapshot_card, transaction_row, transaction_day_group, home_skeleton; pages/home_page.dart.

Modified:
- app_colors.dart (Tailwind category tints, chart palette, hatchOnInk, white10), app_size.dart (new sizes), app_durations.dart (pulse), common_card.dart (light variant), common_hatch_pattern.dart (color override), app_router.dart (detail route constants + idParam), app_en.arb (+ gen-l10n), app_database.dart, app_settings_dao.dart, api_endpoints.dart, failures.dart, failure_message_extension.dart, log_out_use_case.dart, injection_container.dart, app.dart, pubspec.yaml (connectivity_plus, uuid, web_socket_channel, fl_chart).

Deviations to review: rows open details on tap (per 05-screens.md) instead of the web's inline icon buttons; WebSocket uses dart:io so web build no longer compiles (mobile only); schema differs from ANALYSIS §9 (no entityType column, composite PK on group_members + isPending, payerUsername/syncError columns, sync columns on groups/friendships); friend requests queued offline.

Next: add `errorUnexpected` string; build add/edit transaction sheet (features/transactions), transaction details `/transaction/:id`, budget settings `/budget`; register HomeBloc + use cases in DI and the home route; then Friends, Split, Analytics; dart format, flutter analyze, emulator run (boot was incomplete earlier); compare against the website.


## Change log: 2026-12-11 (all tabs built, not yet run)

Result: `flutter analyze` run after the changes below; `dart format lib` run. Nothing run on a device, no API call made, no website comparison done.

Created:
- features/transactions: transaction form bloc + add/edit sheet (Expense/Income), transaction details bloc + page (also used for split expense detail; handles delete and settle share).
- features/budget/presentation: budget settings bloc + page (presets, dates, limit, saved list, delete, overlap warning).
- features/friends/presentation: friends bloc + page (add, friends/pending tabs, accept/reject, sent vs received).
- features/split: split overview domain, Split bloc/page, create group sheet, group detail bloc/page (balances, simplify toggle, add member, settle up, leave/delete), settle-up sheet, split expense detail page.
- features/analytics: analytics overview domain, bloc, page with Overview / Trends / Budget tabs (fl_chart).
- common_components: common_app_bar.
Modified: app_router.dart (all tabs and detail routes), injection_container.dart, app_en.arb, common_text_field.dart (inputFormatters, autofocus), stream_combine.dart (combineLatest2).
Deleted: core/routing/unbuilt_tab_page.dart (all tabs built).

Not built / known gaps:
- Analytics History tab (needs `GET /dashboard/analytics` remote source).
- Split mode in the add sheet (group/friends split with equal/exact/percent/shares) and the "Add Expense" / "+ Split" buttons; editing split expenses is out of scope.
- Add-friend-to-group uses a plain picker sheet, not the web layout.
- Budget shortcut on Profile not added.
- Offline banner is shown on Home, Friends and Split only; Analytics has none.
- Visual comparison with dekhkar.prjly.org not done; layouts at 320-430 px and 1.3x text scale not checked.
- `dart format .` crashes at the project root (cause not investigated); `dart format lib` works.


## Change log: 2026-12-11 (gap pass)

Created:
- features/split/presentation: split_form_bloc.dart (split mode of the add form: group or friends, people, paid by, equal / exact / percent / shares via SplitMath), split_form_sheet.dart. Opened from the Split tab ("Split" button) and from group detail ("Add expense", group fixed).
- features/analytics: History tab (domain entity, repository, use case, Dio data source for `GET /dashboard/analytics`, model, HistoryBloc, history_tab.dart).
Modified:
- profile_shortcuts.dart (Budget settings shortcut), analytics_page.dart (offline banner, History tab), analytics_event.dart, app_router.dart, injection_container.dart, app_en.arb.

Status: `flutter analyze` run after these changes. Still not run on a device or against the real API; not compared with the website.
Not done: remembering the last split choice per user; search box for 10+ people; "Select everyone" shortcut; "We couldn't confirm this was saved" timeout message for creates; the Home "voice" button is out of scope; Home FAB opens Expense/Income only (Split via the Split tab).
Known risk: the History trend `month` string is parsed with YearMonth.parse (format "2026-12" assumed from the API doc).

## Change log: 2026-12-11 (version control)

Note: `CLAUDE.md` §1 says version control is not used; the user asked in chat to start a git repo and push it to GitHub (`Akshita0315/budget-tracker-app`). `CLAUDE.md` still has the old rule.
Modified:
- .gitignore: added local env files, signing keys/keystores, Firebase config files and `.claude/settings.local.json` so secrets stay out of the repo.
- README.md: title changed from `flutter_app` to `budget-tracker-app`.


## Change log: 2026-12-12 (web parity pass: home cards, bottom bar, add form)

Scope note: the user asked for these web features that ANALYSIS.md lists as out of scope (custom categories, payment accounts); they are now built, device-only like the web. Voice entry is still not built.

Created:
- core/data/entry_preferences_store.dart: device-only payment methods, added/removed categories and each record's payment method / phone-made category (AppSettings `user.*` keys, cleared on log out). No schema change.
- features/split/presentation/widgets/split_form_body.dart: the split part of the add form (moved out of split_form_sheet.dart, behaviour unchanged).
Modified:
- features/transactions: add form is now the one form for Expense / Income / Split (amount card with calculator keys, auto icon, inline calendar, payment method and category pills with add and hold-to-delete, budget checkbox, split section); OpenTransactionForm has `asSplit`; opens above the bottom bar (CommonBottomSheet uses the root navigator).
- features/split: split_form_sheet.dart now just opens the shared form in split-only mode; SplitFormBloc takes category / payment method (ChangeSplitEntry) and saves the entry meta.
- features/home: rows show the payment method chip, no time, tap shows inline Delete / Info (and View group for splits), 200 ms swap animation; HomeData / HomeOverview carry the entry meta; HomeBloc can delete (DeleteHomeExpense); spend chart x-axis no longer clipped, tooltip shows exact amount plus "07, Sun".
- core/routing/main_shell.dart, common_components/common_bottom_nav.dart: bar shows Home / Split / Analytics plus a menu button that opens a tile panel with all tabs and a blurred backdrop.
- Details pages (transaction + split): extra bottom padding so Delete is not hidden by the bar.
- app_size.dart, app_colors.dart, app_durations.dart, app_en.arb: new constants and strings for the above.
- common_text_field.dart: optional `prefix` widget.
Deleted: the body of split_form_sheet.dart (moved, not lost).

Status: `flutter analyze` run, zero issues. Not run on a device after these changes; not compared with the website pixel by pixel.
Known gaps: voice entry (hold the add button); payment method is not shown on the details pages; custom categories are sent to the server as "no category".

## Change log: 2026-12-12 (split section of the add form)

Modified:
- features/split/presentation/widgets/split_form_body.dart: rebuilt to match `SplitSummary.tsx` / `SplitExpenseFields.tsx` (summary line with Change / Done, "A group / Friends" pill switch, group dropdown, "Shared by / Split with" chips with check mark, "Select everyone", search from 10 people, "Paid by" dropdown, method pills with hint, per-person rows with unit, amber status text).
- split_form_bloc.dart: new `SelectEveryone` event.
- app_en.arb, app_size.dart (width_36): new strings / constant.
Status: `flutter analyze` zero issues; not run on a device. Not done: the web's "last value filled in for you" placeholder in Amounts / Percent mode.

## Change log: 2026-12-12 (details pages: edit, settle row, home chart bar)

Modified:
- split_expense_detail_page.dart: shares list follows `SplitExpenseDetail.tsx` (dividers, status colours, struck-through settled amount with check, "Settle my share" / "Mark as received" pill under the row that turns into Cancel / Confirm {amount}); Edit button added (split expenses can now be edited in the app).
- split_form_bloc.dart: `OpenSplitForm.editing` fills the form from a saved split; saving replaces the record (settled shares stay settled while the payer is unchanged).
- transaction_form_sheet.dart: editing a split opens the shared form in split mode without the type switch.
- home_snapshot_card.dart: category bar segments use Expanded (they had zero width, so the bar looked empty).
- app_en.arb, app_size.dart: confirmAmount, shareReceived, padding_52.
Status: `flutter analyze` zero issues; not run on a device. The web still cannot edit a split expense.

## Change log: 2026-12-12 (web parity pass: Split, Analytics, Friends, Profile, Budget, details)

Each page was read in `web/src` and ported; Home was already done by the user.

Created:
- common_components/common_animated_logo.dart: `AnimatedLogo.tsx` (idle / loading / success / error keyframes).
- common_components/common_status_sheet.dart: `StatusActionSheet` + `statusSheet.execute` / `showError` (processing at least 900 ms, then success or error, one dark button). Used by group create, add members, settle up, delete group expense, simplify-debts error, friend invite / accept, budget save / delete, settle share.
- features/split/presentation/widgets/split_summary_header.dart: title row and You lent / You owe / Net tiles, shared by the Split tab and group page (the web shows them on both).
- features/split/presentation/widgets/group_action_status.dart: runs a group action with the status sheet.
- features/analytics/presentation/widgets/analytics_charts.dart: chart card, change badge, legend, donut, horizontal bars, combo bar/line chart, budget burn-down (`StatsCharts.tsx`, `HubCharts.tsx`).
- core/domain/category_list.dart: the merged category list (server minus hidden plus phone-made), moved out of TransactionFormBloc so Budget settings can use it.
Modified:
- Split: split_page.dart, group_detail_page.dart (summary header, status sheets, simplify error sheet), create_group_sheet.dart (colour theme picker, description hint, Create disabled while empty, status sheet), settle_up_sheet.dart (handshake title icon, status sheet), group_detail_bloc/event/state (actionCount, actionFailureCount, toggleFailureCount instead of a page-level failure), app_router.dart (group page also gets SplitBloc), pill_select.dart (optional background colour).
- Analytics: analytics_page.dart rewritten (source switch device / my account, month switcher, Overview / Trends / Budget tabs as on web), history_tab.dart rewritten as the "My account" view; analytics_overview.dart (accounts, previous month totals), history_entity/model (category colour, month comparison), analytics bloc/event/state (`SelectAnalyticsSource`).
- Friends: friends_page.dart (inline error, hairline dividers, two-letter initials, status sheets instead of snackbars), friends_bloc.dart (clears old failure on accept / reject).
- Profile: profile_shortcuts.dart (web order: Budget settings in lavender first, then Split, Friends, Analytics; sliders icon; "Configure allowance"), profile_contact_card.dart (email fallback "None").
- Budget: budget_settings_page.dart rewritten to `Budget.tsx` / `BudgetForm.tsx` / `BudgetListItem.tsx` (back button header with cycle chip, form header icon, presets, ₹ field with quick amounts that turn ink, alert threshold select, live summary, inline error box, "Saved!" for 2 s, saved list with active ring / upcoming / past icon colours, inline "Delete?" confirm, Categories and Payment methods cards with ×). budget_settings_bloc/event/state (threshold, categories, methods, removed counters, `formReason`).
- Budget alert threshold stored end to end: budgets_table.dart (new column, **schema v2** with an `addColumn` migration, no data dropped), budget_entity.dart, budget_model.dart (sent as `alertThreshold`), local data source, sync handler, repository, save use case. Drift code regenerated.
- Transaction details: web header (arrow back, "Expense details" 18), 56 icon, 15 / 28 text, nested facts card with Account and Sync rows, "Counts in budget" for income too, Edit / Delete side by side (Delete in danger-soft). transaction_details_bloc/state (account from the entry meta; settle counters). common_button.dart: `dangerSoft` variant.
- Split expense detail: settling a share shows the status sheet ("Settling…" → "Settled!").
- common_text_field.dart (`isLabelVisible`, `textSize`), common_bottom_sheet.dart (title icon), app_size.dart, app_colors.dart, app_durations.dart, injection_container.dart, app_en.arb: constants, strings and DI for the above.
Deleted: 63 ARB strings no longer used anywhere (old split, analytics and budget wording).

Deviations (recorded):
- The backend accepts `alertThreshold` but does not store or return it, so after a refresh from the server a budget shows 80 %, exactly as the web does.
- Budget delete and transaction delete keep a confirmation step (web budget list has an inline confirm; web transaction delete has none — the app keeps its dialog).
- Friends keeps the sent / received split of pending requests (web shows accept / reject on all of them).
- Analytics category totals are grouped by server category; categories made on the phone count as "Other" (the server does not know them).
- Group colour theme in Create group is visual only, as on the web (not sent to the server).
- Profile: Notifications (web push), Excel backup and PWA install guides are web-only and not ported.
- Small pills (presets, quick amounts, category chips) use the web's sizes, below the 48 dp touch-target rule, for fidelity.

Status: `flutter gen-l10n`, `dart run build_runner build`, `dart format lib` and `flutter analyze` run: zero issues. Not run on a device or emulator; no screen was compared with the website visually, so spacing and chart rendering are unverified. The schema v2 migration has not been exercised on an existing install.

## Change log: 2026-12-12 (shared transaction card for group expenses)

- Created `lib/common_components/common_transaction_card.dart`: `CommonTransactionCard` (icon, title, chip row, amount + note, tap-to-swap actions), `CommonTransactionAction`, `CommonTransactionChip`. Mirrors web `TransactionCardView.tsx`.
- Modified `lib/features/home/presentation/widgets/transaction_row.dart`: now a stateless wrapper that maps a `FeedItem` onto `CommonTransactionCard`; same chips, notes and actions as before.
- Modified `lib/features/split/presentation/pages/group_detail_page.dart`: group expenses render as `CommonTransactionCard` rows (Split/Settlement chip, "<payer> paid ₹X" chip, date chip; lent/owe/settled summary on the right) inside one nested white card with dividers, same as the home day list. Removed `_MiniAction` and the old grey per-item card.

Status: `dart format .` and `flutter analyze` run: zero issues. Not run on a device; the group page was not checked visually.

## Change log: 2026-12-12 (group expenses grouped by day)

- Created `lib/common_components/common_transaction_day_header.dart`: `CommonTransactionDayHeader`, moved out of the home day group (was private `_DayHeader`/`_Total`) so the group page can reuse it; optional `showMonth` adds "· Dec 2026" for lists that span months.
- Modified `lib/features/home/presentation/widgets/transaction_day_group.dart`: uses `CommonTransactionDayHeader`; no visual change.
- Modified `lib/common_components/common_transaction_card.dart`: optional `subtitle` line (12 px, muted) under the title.
- Modified `lib/features/split/presentation/pages/group_detail_page.dart`: removed the date chip; "<payer> paid ₹X" is now the grey subtitle instead of a chip; expenses are grouped by day (newest first) under the home day header, one nested white card per day. Group days show no totals pills.

Status: `dart format lib` and `flutter analyze` run: zero issues. Not run on a device; not checked visually.

## Change log: 2026-12-12 (split expense details buttons)

- Modified `lib/features/split/presentation/pages/split_expense_detail_page.dart`: Edit and Delete now sit side by side in one row with pencil and trash icons, 44 px high, Delete as `dangerSoft`, same as the transaction details page. Settlements still show Delete only (full width).

Status: `dart format lib` and `flutter analyze` run: zero issues. Not checked on a device.

## Change log: 2026-12-12 (group screens polish)

- Modified `lib/features/split/presentation/pages/group_detail_page.dart`: removed the repeated summary tiles; Add member and Delete/Leave moved into one overflow menu (confirm step kept); Settle up and Pay buttons use the outline variant; section title icons dropped; member balances are ledger rows with tabular figures instead of colored pills; "all settled" is plain text; off-grid 14/6 values snapped to 12/8; debt amount weight 600 → 500.
- Modified `lib/features/split/presentation/pages/split_page.dart`: group avatar on the neutral surface instead of lavender; settled shown as muted text instead of a mint pill; balance label muted, only the figure colored; tabular figures; 14/6 spacing snapped to 12/8.
- Modified `lib/l10n/app_en.arb`: added `groupOptions` (overflow menu tooltip).
- Deliberate departure from the website for these two screens, requested by the user (polish pass).

Status: `flutter gen-l10n`, `dart format`, `flutter analyze` run: zero issues. Not checked on a device.

## Change log: 2026-12-12 (home polish)

- Modified `lib/features/home/presentation/widgets/home_budget_card.dart`: removed the 2 px mint/ink border used as filter state (the hint now brightens instead); padding even 20; filter hint muted instead of mint; tabular figures on the allowance; 6 → 8 gap.
- Modified `lib/features/home/presentation/widgets/home_snapshot_card.dart`: Analytics link is a flat text link with an arrow instead of a raised pill; change line is plain colored text instead of a chip; chart fill 40% → 15%; legend weight 500 → 400; 6 → 8 gaps; tabular figures; dropped unused chip import.
- Modified `lib/features/home/presentation/pages/home_page.dart`: Show all is a quiet text button without the ✕; add button elevation 8 → 2.
- Deliberate departure from the website, requested by the user (polish pass).

Status: `dart format` and `flutter analyze` run: zero issues. Not checked on a device.

## Change log: 2026-12-12 (onboarding redesign)

- Created `lib/features/auth/presentation/widgets/onboarding_art.dart`: illustration slot that falls back to the logo while the PNG is not in `assets/images/` yet.
- Created `lib/features/auth/presentation/widgets/auth_loading_view.dart`: full-screen "Signing you in" / "Setting up your budget" state with the blob illustration that blinks once.
- Modified `lib/features/auth/presentation/pages/welcome_page.dart`: edge-to-edge illustration (52% of height) over the canvas, brand row, left-aligned headline, one primary button and an "I already have an account" link. Removed mint gradient, hatch, wave, frosted logo tile, uppercase tagline and buttons.
- Modified `lib/features/auth/presentation/widgets/auth_form_layout.dart`: plain top bar (back + wordmark), 24/500 title, 14 px subtitle, no button shadow, no watermark; swaps to `AuthLoadingView` while `loadingTitle` is set and submitting.
- Modified `lib/features/auth/presentation/widgets/verification_code_step.dart`: envelope illustration instead of the logo badge; removed the duplicate "Code sent to" line (the subtitle carries the email).
- Modified `lib/features/auth/presentation/pages/login_page.dart`, `signup_page.dart`: pass loading titles; 14 → 16 spacing.
- Modified `lib/core/constants/app_assets.dart`: four onboarding image paths.
- Modified `lib/l10n/app_en.arb`: sentence-case, no exclamation marks, new welcome copy, "Check your email"; added `haveAccountLink`, `authLoadingSignIn`, `authLoadingSetup`, `authLoadingHint`.
- Deleted `lib/features/auth/presentation/widgets/auth_wave.dart`: no longer used.
- Deliberate departure from the website, requested by the user (unslop redesign).

Known: illustrations not added yet (logo fallback shows). Not checked on a device.
Status: `flutter gen-l10n`, `dart format`, `flutter analyze` run: zero issues.

## Change log: 2026-12-12 (illustrations added)

- Created `assets/images/onboarding_welcome.png`, `onboarding_email.png`, `onboarding_loading.png`, `onboarding_loading_blink.png`, `empty_transactions.png`, `empty_groups.png`, `empty_group_expenses.png`: user-generated clay illustrations, squares scaled to 640 px with ffmpeg; the two empty-state scenes are crops of one combined image.
- Moved `features/auth/presentation/widgets/onboarding_art.dart` → `lib/common_components/common_illustration.dart` (`CommonIllustration`): now shared by auth, home and split.
- Modified `lib/core/constants/app_assets.dart`: three empty-state paths.
- Modified `home_page.dart`, `split_page.dart`, `group_detail_page.dart`: empty states show their illustration instead of an icon or logo.
- Modified `welcome_page.dart`: bottom of the photo fades into the canvas in light theme; in dark theme it ends on a 28 px rounded edge instead.
- Web: copied the same files to `web/public/illustrations/`; `Auth.tsx` welcome hero uses the photo with the same copy as the app, the code step uses the envelope; `Home.tsx`, `Split.tsx`, `GroupDetailView.tsx` empty states use the illustrations.

Status: `dart format`, `flutter analyze`: zero issues. Web `tsc --noEmit` clean; eslint on `Auth.tsx` has one existing error (set-state-in-effect, line 94), none new. Web welcome checked in the browser at 375 px, light and dark. App not checked on a device.

## Change log: 2026-12-12 (analytics polish)

- Modified `lib/features/analytics/presentation/pages/analytics_page.dart`: Spent on the ink card (32 px, tabular) with on-ink change line; Saved/Income plain cards (lavender removed); insights as tone-dot rows instead of tinted boxes; chart-card icons removed; month-vs-month uses mint-deep for this month; compare/accounts rows 40 px tall; Daily 140 px and Weekdays 120 px under the 200 px six-month chart; only the busiest weekday is accented; budget status chips and pace box became plain colored text (700 → 500); no-budget card uses an illustration slot; tabular figures; 6/10/14 spacing snapped to 8/12.
- Modified `lib/features/analytics/presentation/widgets/analytics_charts.dart`: `AnalyticsChartCard` drops `icon`, adds `emptyArt`; `ChangeBadge` 12 px regular with theme colors and `isOnInk`; legend text muted; tooltip without shadow, 12/8 padding; donut center "Spent" sentence case, list with dots and tabular figures; burn fill 35% → 15%.
- Modified `lib/features/analytics/presentation/widgets/history_tab.dart`: chart icons removed, spacing snapped.
- Modified `lib/core/constants/app_assets.dart`: three analytics empty-state paths (images not added yet; logo fallback shows). `app_size.dart`: added `height_120`.
- Deliberate departure from the website, requested by the user (unslop pass). Web analytics not changed.

Status: `dart format`, `flutter analyze`: zero issues. Not checked on a device.

## Change log: 2026-12-12 (profile redesign, analytics and avatar images)

- Modified `lib/features/profile/presentation/pages/profile_page.dart`: one grouped settings list (header, Account, Manage, Appearance, Log out) at a 16 px page edge; title without icon or subtitle.
- Created `lib/features/profile/presentation/widgets/profile_header.dart` (72 px avatar, name, handle), `profile_section.dart` (section label, row card, value and action rows), `profile_log_out_sheet.dart` (confirmation sheet; warns with the count of unsynced changes, which log-out deletes).
- Deleted `profile_hero_card.dart`, `profile_contact_card.dart`, `profile_shortcuts.dart`, `profile_appearance_card.dart`, `profile_logout_card.dart`: replaced by the above.
- Modified `lib/l10n/app_en.arb`: added `profileAccountSection`, `profileManageSection`, `logOutBody`, `logOutUnsynced`; shorter title and question; removed 11 unused strings.
- Modified `lib/core/constants/app_size.dart` (`height_72`), `app_assets.dart` (`profileAvatarEmpty`, `profileLogOut`).
- Created `assets/images/analytics_no_history.png`, `analytics_no_spending.png`, `analytics_no_budget.png`, `profile_avatar_empty.png`: user-generated, margins trimmed and scaled with ffmpeg.
- Modified `analytics_page.dart` (weekdays empty state is text only, so a screen does not repeat the same picture as Daily), `history_tab.dart` (monthly empty art), `budget_settings_page.dart` (no-budgets card uses the illustration).
- Web: same files in `web/public/illustrations/`; `ChartCard.tsx` takes `emptyArt`; used in `Stats.tsx`, `AccountAnalytics.tsx`, `Budget.tsx`; `Profile.tsx` shows the mascot avatar when the account has no name. Web profile layout not changed.
- Deliberate departure from the website, requested by the user (unslop pass).

Known: `profile_logout.png` not provided yet; the log-out sheet shows the logo.
Status: `flutter gen-l10n`, `dart format`, `flutter analyze`: zero issues; web `tsc -b` clean. App not checked on a device.

## Change log: 2026-12-12 (web: app polish passes ported)

All paths under `web/src/`. Requested by the user: the web app should match the polished Flutter screens.

- Home: modified `pages/Home.tsx`, `components/budget/DailyBudgetCard.tsx`, `components/home/HomeSnapshot.tsx`, `components/charts/SpendSparkline.tsx`, `components/transaction/AddTransactionForm.tsx`: no mint ring for the filter state, flat Analytics link, change as plain text, quieter chart fill and button shadow.
- Groups: modified `pages/Split.tsx`, `components/split/GroupCard.tsx`, `components/split/GroupDetailView.tsx`: summary tiles only on the list, group menu (Add member / Delete group), member balances as ledger rows, outline payment buttons, section icons removed. Also fixed the wrapped icon in the "Create your first group" button.
- Sign-in flow: modified `pages/Auth.tsx`: plain top bar instead of the wave header, app copy, 52 px button, envelope on the code step, watermark removed. Created `components/auth/AuthLoadingView.tsx`: full-screen loading while a session opens.
- Analytics: modified `pages/Stats.tsx` and `components/charts/` (`StatsCharts`, `HubCharts`, `ChartCard`, `ChartTooltip`, `ChangeBadge`, `AccountAnalytics`); created `components/charts/legend.ts`: ink Spent card, tone-dot insights, icons removed, app chart sizes and accents. The shared chart pieces also restyle the Finance hub.
- Profile: rewrote `pages/Profile.tsx` as one settings list; created `components/profile/ProfileSection.tsx` and `LogOutSheet.tsx` (warns with the unsynced count, because log-out clears the local database); `components/common/ExcelTools.tsx` now renders rows. Notifications, Excel backup and install guides are web-only and stay, in the same row style.
- `index.css`: added `--color-warning` and `--color-danger-on-ink`; mint accent cards keep dark green and red text in the dark theme.

Known: `profile_logout.png` not provided yet; the log-out sheet shows the logo.
Status: web `tsc -b` clean, 109 tests pass, eslint unchanged (15 errors and 1 warning, all there before). Pages behind login were checked with sample data, not a real account.

## Change log: 2026-12-12 (everyday illustrations, app and web)

Requested by the user: pictures that show in normal use, not only on empty screens.

- Created 13 images in `assets/images/` and `web/public/illustrations/`: `budget_happy`, `budget_watchful`, `budget_over`, `group_trip`, `group_home`, `group_food`, `group_party`, `group_friends`, `analytics_spent`, `analytics_saved`, `analytics_insights`, `profile_banner`, `profile_logout`. User-generated, margins trimmed and scaled with ffmpeg.
- Created `lib/common_components/common_art_band.dart` (mint strip with an illustration) and `lib/features/split/presentation/widgets/group_cover.dart` (picks the group picture from a word in the name; `group_friends` otherwise).
- Modified `lib/core/domain/budget_math.dart`: `BudgetMood` (over, watchful from the alert threshold, happy). `home_budget_card.dart` shows the matching pot; the status chip moved under the allowance.
- Modified `split_page.dart`, `group_detail_page.dart` (cover on top), `analytics_page.dart`, `history_tab.dart` (pictures in Spent, Saved, What stands out), `profile_header.dart`, `profile_page.dart` (banner with the avatar overlapping), `app_assets.dart` (paths).
- Web: same placement. Created `components/ui/ArtBand.tsx`, `components/split/GroupCover.tsx`; modified `GroupCard`, `GroupDetailView`, `DailyBudgetCard`, `AccountAnalytics`, `LogOutSheet`, `Stats`, `Profile`, `index.css` (`--color-cover-band`).

Status: `dart format`, `flutter analyze`: zero issues. Web `tsc -b` clean; checked in the browser with sample data at 375 and 320 px. App not checked on a device.

## Change log: 2026-12-12 (safe retries and changes-only refresh)

Requested by the user, together with matching backend and web changes: prepare for more users on free hosting.

- Modified `ledger_sync_handler.dart`, `ledger_remote_data_source.dart`: creates of expenses and groups send a device-chosen `id`, so a repeat is saved once.
- Modified `dio_exception_mapper.dart`: 408 and 429 are retried later, not treated as a rejected record.
- Created `features/ledger/data/models/expense_changes_model.dart`. Modified `group_model.dart`, `ledger_remote_data_source.dart`, `ledger_local_data_source.dart`, `ledger_repository_impl.dart`, `expenses_dao.dart`: refresh sends `?since=` and downloads only changed expenses; full download once a day. The cursor is kept in `AppSettings` under the signed-in user's prefix.

Needs the backend with these changes deployed first; an older server is still handled (full download).
Status: `dart format`, `flutter analyze`: zero issues. Not run on a device or against a server.


## Change log: 2026-12-31 (onboarding journey)

The welcome screen is now a five-step intro (welcome, budget, spend, split, ready), the same as `web/src/components/onboarding`. Only the budget amount is kept: it becomes the first budget of a new account. Purchases and the dinner are practice.

Created:
- features/onboarding: domain (steps and practice items, `StarterBudget` rules, repository, six use cases), data (device settings `intro_seen` and `intro_starter_amount`; not under `user.`, so log out keeps them), presentation (OnboardingBloc, OnboardingPage, stage, panel, clay blob with drawn pupils and eyelids, receipt, pizza, amount field and slider, budget card).
- assets/images: onboarding_you, onboarding_friend_mint / _lavender / _cream, onboarding_coin, onboarding_pizza. Interim art cut from the existing illustrations. The characters have blank eyes; if an image is replaced, update its line in `blob_art.dart`.
Modified:
- app_router.dart: `/welcome` opens OnboardingPage; sign-up loads the starter amount.
- signup_bloc / event / state, signup_page: subtitle names the budget; after sign-up the budget is saved. login_bloc: signing in drops the starter amount.
- data_sync repository: `waitUntilReady(userId)`, so the first budget is saved only after data of an earlier account was removed.
- injection_container.dart, app_assets / app_colors / app_durations / app_size, app_en.arb (`intro*`, line break in `welcomeTitle`).
Unused now, not deleted: features/auth/presentation/pages/welcome_page.dart and onboarding_welcome.png.

Status: `dart analyze lib` reports no issues. Screens were rendered and driven headlessly outside the project at 320, 360, 390 and 412 px, light and dark, and at 1.3x text. Not run on a device or emulator.


## Change log: 2026-12-31 (sign-up, code and sign-in pages)

Requested by the user: the one long sign-up form, the code page and the password page redesigned, same as `web/src/pages/Auth.tsx`.

- Sign-up asks one question at a time (name, email, password, code) while a member card on the stage fills in. The username is suggested from the name and gets its own field only when the user wants another one or it is taken. The phone number stays optional, behind "Add a phone number". Server errors return to the question they are about.
- Sign-in offers the emailed code at any time, not only after a failed password.
- The blobs follow the cursor and shut their eyes at a password; "you" peeks with one eye when it is shown.

Created: features/auth/presentation/widgets: auth_scene, auth_stage, auth_field, auth_inline_prompt, member_card.
Moved: clay blob and blob art from features/onboarding to common_components (common_clay_blob, common_blob_art), now with shut eyes.
Modified: signup_bloc / event / state (`SignupStep`), auth_form_types, auth_validator (email format, one rule per question), failures and failure_message_extension (`emailInvalid`), signup_page, login_page, verification_code_input (coins), verification_code_step, app_colors, app_size, app_en.arb (shorter copy, unused strings removed).
Unused now, not deleted: auth_form_layout.dart.

Status: `dart analyze lib` reports no issues. Rendered and driven headlessly outside the project at 320, 360 and 390 px, light and dark, 1.3x text and with a keyboard inset. Not run on a device or emulator.

## Change log: 2026-12-31 (final onboarding art)

Replaced the interim art with images supplied by the user, as WebP (5 to 44 KB each): onboarding_you, friend_green, friend_lavender, friend_cream, holder, hands, mail, coin, pizza. `hands` is cut from `holder` and drawn over the member card. The envelope now has live eyes. Eye positions and clay colours are in `common_blob_art.dart`. Unused now, not deleted: onboarding_email.png, onboarding_welcome.png.

## Change log: 2026-12-31 (payment methods and categories synced to the account)

Requested by the user, with matching backend and web changes: names the user adds or removes should be on all their devices.

Created: `core/data/labels_remote_data_source.dart` (`POST /labels/sync`), `core/sync/label_sync.dart` (compares the phone's lists with the last agreed snapshot, so offline edits and removals travel; same rules as `web/src/services/labelSync.ts`).
Modified: `entry_preferences_store.dart` (read, write and watch the lists; adding a removed custom name now restores it), `api_endpoints.dart`, `data_sync_repository_impl.dart` and `injection_container.dart` (sync on start, on reconnect and a second after a change).
Not synced: which payment method or custom category each record has, still kept per phone.

Needs the backend with migration `000014_add_user_labels` deployed first; with an older server the lists stay local.
Status: `dart format`, `flutter analyze`: zero issues. Not run on a device or against a server.

## Change log: 2026-12-31 (my share of a split in the budget)

Requested by the user, with matching backend and web changes: choose whether my own share of a split counts in my budget, for bills I add and bills others add. Money lent is neither budget nor spending, and shrinks as shares are settled.

- The choice is stored per share (`expense_splits.include_in_budget`), so each person decides only for themselves. Default: counts.
- Created `common_components/common_checkbox_tile.dart` (replaces the private checkbox in the transaction form), `features/ledger/domain/usecases/set_share_in_budget_use_case.dart`.
- Modified database: schema version 3 adds `ExpenseSplits.includeInBudget`.
- Modified `feed.dart`: a split counts by my share's flag; `lent` leaves out settled shares and turns into "Settled". `transaction_row.dart`: "Not in budget" also on splits.
- Modified the ledger data layer, sync handler and `SyncOperation` (`setShareInBudget`, `PATCH /expenses/:id/budget`, works offline), `split_form_bloc.dart`, `transaction_form_sheet.dart`, `split_expense_detail_page.dart`, transaction details bloc and event, `injection_container.dart`, `api_endpoints.dart`, `app_en.arb`.

Needs the backend with migration 000013 deployed first.
Known: a group "settle up" payment is not tied to one bill, so it changes balances but not the "Lent" text of a bill; settling a share does.
Status: `dart format`, `flutter analyze`: zero issues. Not run on a device.

## Change log: 2026-12-31 (no logo on the first intro screen)

Requested by the user, to match the web.

- Modified `features/onboarding/presentation/widgets/onboarding_panel.dart`: removed the logo and app name from the welcome step.

Status: `dart format`, `flutter analyze`: zero issues. Not run on a device.
