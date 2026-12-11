Read this file fully at the start of every session. These rules are mandatory and override any default habits.

---

## 1. Session Start Checklist

At the start of every session, before writing any code:

1. Read this file.
2. Read `docs/PROGRESS.md` (create it if it doesn't exist) to see what is done, in progress, and pending.
3. Read `docs/ANALYSIS.md` (reference analysis: screens, API endpoints, data models, design tokens). If it doesn't exist, Phase 1 analysis is not done yet. Do that first.
4. Scan the `lib/` folder structure to understand the current state of the code.
5. State a short plan for this session (which feature or screen, which files) before editing.

At the end of every session:

1. Update `docs/PROGRESS.md` (done / in progress / next / known issues).
2. Add an entry to the change log in `docs/PROGRESS.md`: date, files created, files modified, files deleted, and a one-line reason for each change. This log is the only record of changes, so keep it accurate.
3. Run `dart format .` and `flutter analyze`, and report the real results.

Version control is not used in this project. Do not run git commands or create git files.

---

## 2. Project Overview

Recreate an existing budget-tracker website as a production-quality Flutter mobile app (Android + iOS).

| Reference | URL | Source of truth for |
|---|---|---|
| Live website | https://dekhkar.prjly.org | Mobile UI, styling, layouts, interactions |
| GitHub repo | https://github.com/YashRaj9211/budget-tracker | Features, **existing API**, business logic, models, assets, fonts |
| Documentation | https://notionlike.prjly.org/s/aw_2cCF6o9YUuokkOVEyBtAImzRpO-Kn/pages/59f6c061-8d53-4215-b538-c5f2d0aa3d90?v=f24c43af-424c-4ef6-a14a-44ceceb13496&p=8d706be6-13a1-421d-9bbd-61bdf0c1b0cf&pm=s | Documented requirements and workflows |

Conflicts: website wins for visuals, repo wins for API and logic, documentation adds requirements. Report conflicts instead of choosing silently. This file wins for architecture and coding standards.

If a reference is not accessible, say so. Never invent features, endpoints, fields, or visual values.

---

## 3. Tech Stack

- Flutter, Dart (sound null safety)
- Feature-first Clean Architecture
- `flutter_bloc` (**BLoC only, no Cubit**) + `equatable`
- `get_it` (service locator `sl`)
- `go_router` for navigation
- `dio` for networking
- `drift` for local persistence (`drift_dev` + `build_runner` for codegen)
- `flutter_secure_storage` (tokens only, if auth exists), `connectivity_plus` (sync)
- `flutter_svg`, `intl`, `fl_chart` (only if the website has charts)
- `flutter_localizations` + gen-l10n (ARB)
- `flutter_lints`

### Never use
`http`, Navigator 1.0 `onGenerateRoute` as the router, auto_route, GetX, Riverpod, Provider for feature state, Cubit, sqflite or Hive as primary storage, freezed, json_serializable, injectable, WebView-as-UI.

### No automated tests
Do not write tests or add testing dependencies. Keep code testable through DI and layer separation.

---

## 4. Commands

```
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # after any Drift table/DAO change
flutter gen-l10n                                            # after any ARB change
dart format .
flutter analyze                                             # must be zero errors and zero warnings
flutter run
```

Never edit `*.g.dart` files by hand. Never claim a command passed unless you actually ran it.

---

## 5. Architecture

```
lib/
├── main.dart
├── app.dart
├── app_imports.dart          # barrel file for common imports
├── injection_container.dart  # final sl = GetIt.instance; async init()
├── l10n/                     # app_en.arb
├── common_components/        # Common* reusable widgets
├── core/
│   ├── constants/            # AppColors, AppSize, AppAssets, AppFontStyles, api_endpoints
│   ├── theme/                # AppTheme
│   ├── routing/              # app_router.dart
│   ├── network/              # Dio client, interceptors, network_info
│   ├── database/             # AppDatabase, tables/, daos/
│   ├── error/                # exceptions.dart, failures.dart
│   ├── extensions/           # context.l10n etc.
│   └── utils/
└── features/<feature>/
    ├── data/         datasources/ models/ repositories/
    ├── domain/       entities/ repositories/ usecases/
    └── presentation/ bloc/ pages/ widgets/
```

- Dependency rule: **Presentation → Domain ← Data**. Domain is pure Dart (no Flutter, Dio, or Drift imports).
- Flow: UI → BLoC → UseCase → Repository interface → Repository impl → Remote (Dio) / Local (Drift) data source.
- Create only confirmed features. No empty folders, placeholder files, or pass-through use cases with no value.
- Use package imports (`package:<app>/...`) and `app_imports.dart`. No deep relative imports across features.

---

## 6. Coding Standards (Mandatory)

### Design system: no hardcoded UI values
- Colors only through `AppColors` (e.g. `AppColors.white100`, `AppColors.baseGrey400`). Never `Colors.x` or `Color(0x..)` in widgets.
- Sizes only through `AppSize` (e.g. `AppSize.padding_16`, `AppSize.space_14`, `AppSize.radius_12`, `AppSize.fontSize_18`).
- Text styles only through `AppFontStyles`. No inline `TextStyle` with literals.
- Asset paths only through `AppAssets`. SVGs via `SvgPicture.asset`.
- Strings only through `context.l10n.xxx`. Use ARB placeholders and plurals.
- Route names/paths only through `AppRouter` constants.
- Values come from the website's real CSS. Never invent a palette.

### Widgets
- Reuse `Common*` components (`CommonAppBar`, `CommonButton`, `CommonTextField`, `CommonCircularProgressIndicator`, `CommonAvatar`, `CommonEmptyView`, `CommonErrorView`, `CommonConfirmationDialog`, `CommonSnackbar`) **before** creating any new widget.
- Feature widgets go in `features/<feature>/presentation/widgets/`.
- Each screen = public `XxxPage` (entry point, initial event) + private `_XxxView` (UI).
- Split complex UI into private widget classes (`_Header`, `_SummaryRow`), not helper methods returning widgets.
- `const` constructors with `super.key`, `required` named params, optional callbacks (`VoidCallback? onTap`).
- `Material` + `InkWell` with matching `borderRadius` for tappable cards.
- `maxLines` + `TextOverflow.ellipsis` on dynamic text.
- `StatelessWidget` by default. `StatefulWidget` only for controllers or animations. Business state never in `setState`.
- Dispose all controllers, FocusNodes, and subscriptions.

### BLoC
- Files: `xxx_bloc.dart`, `xxx_event.dart`, `xxx_state.dart`.
- Events: immutable, `Equatable`, `const`, verb-first names (`LoadTransactions`, `AddTransaction`).
- State: one immutable class with a **status enum** (`initial, loading, loaded, empty, failure`), data fields, error message, `copyWith`, all fields in `props`, unmodifiable lists.
- Register `on<Event>(_onEvent)`. Handlers named `_onLoad`, `_onAdd`, etc.
- Use cases injected through the constructor as private final fields. BLoCs never touch Dio, Drift, or repositories.
- No dummy or hardcoded data in BLoCs. No Flutter imports in BLoC files. No `BuildContext`, no navigation in BLoCs.
- `emit.forEach` for Drift streams. `droppable` for submits, `restartable` + debounce for search.
- Side effects (navigation, snackbars) via `BlocListener` with `listenWhen`.

### Routing (go_router)
- All routes in `core/routing/app_router.dart`. Names and paths as `static const` in `AppRouter`.
- `MaterialApp.router(routerConfig: ...)`.
- One typed args class per screen that needs data, in its own file: `presentation/pages/<screen>_page_arguments.dart`. Only the fields that screen needs. Never reuse another screen's args or build an unrelated entity just to pass data. Never define args classes inside `app_router.dart`.
- IDs via path params. Typed objects via `extra`, validated with `is` checks. Invalid values go to the fallback page. No blind casts.
- BLoCs provided at route level: `BlocProvider(create: (_) => sl<XBloc>(), child: const XPage())`.
- `StatefulShellRoute.indexedStack` for bottom navigation (if the website has it).
- `errorBuilder` fallback page. Navigate with `context.pushNamed` / `goNamed` / `pop` only.
- Navigation IDs mapped through enums with `value` + `fromString`. No magic-string comparisons.
- `PopScope` for unsaved forms. Guard against double taps.

### Dependency injection
- Register order: external → core → DAOs → data sources → repositories (as interfaces) → use cases → BLoCs.
- Lazy singletons for services, DB, repositories, use cases. **Factories for BLoCs.**
- Call `sl()` only at BlocProvider creation. Never construct repositories or data sources in widgets.

### Networking (Dio)
- **Use the real API from the GitHub repo.** Never invent, rename, or mock endpoints. Keep request/response contracts exactly.
- One Dio client: base URL from `--dart-define`, timeouts, JSON headers. Endpoints in one constants file.
- Interceptors: auth (only if the API uses auth), logging in debug only, retry for idempotent transient failures.
- All Dio calls only in remote data sources. Manual `fromJson`/`toJson` in `*Model` classes, with mappers to `*Entity`.
- Map `DioExceptionType` to typed exceptions (Timeout, Network, Unauthorized, NotFound, Client, Server, RequestCancelled, Parsing).
- `CancelToken` for search. `Future.wait` for independent dashboard calls.

### Persistence (Drift, offline-first)
- Drift is the UI's single source of truth. Expose `watch()` streams.
- Money as **integer minor units** (`amountMinor`) + currency code. Never `RealColumn` or `double` for money.
- Sync columns: `serverId`, `updatedAt`, `syncStatus`, `isDeleted`. A `SyncQueue` table for pending writes.
- Foreign keys enabled in `beforeOpen`. Explicit `schemaVersion` + step-by-step migrations. Never drop user data.
- `transaction(...)` for atomic writes. Query builder or parameterized queries only.
- Read: local first → fetch if online → upsert → stream updates UI. Write: local as pending → queue → push when online → mark synced. Last-write-wins by `updatedAt` unless the backend says otherwise.

### Errors
- Data layer throws typed exceptions. Repositories return `Either<Failure, T>` (or a sealed result).
- BLoC maps failures to localized messages. Never show raw errors or stack traces.
- Empty ≠ failure. Offline with cache = show data + offline indicator.
- Never swallow exceptions. Global handlers via `FlutterError.onError` and `PlatformDispatcher.instance.onError`.

### Money and dates
- `Money` value object. Parse input from strings. All financial calculations only in the domain layer.
- Store dates in UTC, show in local time. Handle month/period boundaries correctly.

### Security
- No secrets in code. Tokens only in `flutter_secure_storage`. No financial data or tokens in logs. No `print`.
- HTTPS only. Never disable certificate checks. Don't invent auth if the reference app has none.

### General quality
- Effective Dart, zero analyzer warnings, SOLID, DRY, KISS.
- Naming: PascalCase classes, camelCase members, snake_case files, `_` for private.
- File suffixes: `_page`, `_bloc`, `_event`, `_state`, `_entity`, `_model`, `_repository`, `_repository_impl`, `_remote_data_source`, `_local_data_source`, `_use_case`, `_page_arguments`.
- No `!` to silence the analyzer. Handle nulls explicitly (`value?.trim() ?? ''`).
- `final`/`const` by default. No magic numbers or strings, dead code, commented-out code, unused imports, or deprecated APIs.
- Comments only for non-obvious business rules.

---

## 7. UI Fidelity Rules

- The UI must replicate the **mobile** layout of https://dekhkar.prjly.org. Do not redesign or create a generic budget app.
- Check layouts at 320, 360, 375, 390, 412, 430 px widths. Zero overflow, clipping, or overlap.
- `SafeArea`, keyboard-safe forms, `MediaQuery.sizeOf`, `LayoutBuilder`, text scaling up to 1.3x.
- `ListView.builder` / slivers with `ValueKey`s. Lightweight `build()`. `BlocSelector` / `buildWhen` to limit rebuilds.
- `Semantics` labels on icon-only buttons and charts. Touch targets ≥ 48×48 dp.
- Never claim visual accuracy without comparing against the website. List what is unverified.

---

## 8. How to Work

- Work in small increments: one feature or one screen at a time, fully finished (UI + BLoC + data + navigation) before moving on.
- Follow the phases: Analysis → Foundation → Domain/Data → UI → BLoC → Sync/functionality pass → Quality review.
- Before creating a file, check whether an equivalent exists (Common component, constant, extension, args class). Extend it instead of duplicating.
- Respect the existing structure and naming. Do not restructure folders or rename files without asking.
- Since there is no version control, never delete or overwrite large parts of a working file without asking first. Make focused edits instead of rewriting whole files.
- If a requirement is unclear or references conflict, ask or record it in `docs/PROGRESS.md`. Don't guess.
- When a fix doesn't work, find the root cause before trying another change. Don't stack speculative fixes.
- Be honest: report what you ran, what passed, what failed, and what is unverified.
