# 02. Architecture

## Packages

Add with `flutter pub add` and use the current stable versions.

| Need | Package |
|---|---|
| State | `flutter_bloc`, `bloc_concurrency`, `equatable` |
| HTTP | `dio` |
| Routing | `go_router` |
| Dependency injection | `get_it` |
| Token storage | `flutter_secure_storage` |
| WebSocket | `web_socket_channel` |
| Cache file location | `path_provider` |
| Theme preference, last split choice | `shared_preferences` |
| Formatting | `intl` |
| Charts | `fl_chart` |
| Icons | `lucide_icons_flutter` (web uses Lucide) |
| JSON | `json_annotation`, dev: `json_serializable`, `build_runner` |
| Tests | dev: `bloc_test`, `mocktail` |

Bundle the Poppins font files as assets so text renders correctly offline.

## Folders

```
lib/
  main.dart
  app/            app.dart, router.dart, di.dart, shell.dart (bottom bar)
  core/
    config/       env.dart
    network/      api_client.dart, auth_interceptor.dart, api_exception.dart
    realtime/     socket_service.dart
    storage/      token_store.dart, snapshot_cache.dart
    money/        money.dart, amount_expression.dart
    dates/        calendar_date.dart
    theme/        app_colors.dart, app_theme.dart, theme_cubit.dart
    widgets/      shared widgets from 06-design-system.md
  domain/         pure Dart, no Flutter imports
    models/       user, expense, split_share, group, friend, friend_request, category, budget
    logic/        split_math.dart, balances.dart, budget_math.dart, analytics.dart, category_suggester.dart
  data/
    dto/          JSON classes, mirror 03-api.md
    repositories/ auth, expense, group, friend, budget, category, analytics
  features/
    auth/  home/  transaction_form/  budget/  split/  friends/  analytics/  profile/
      each: bloc/  view/  widgets/
test/             mirrors lib/
```

## Layers

```
Widget  →  Bloc/Cubit  →  Repository  →  ApiClient (Dio)
                 ↓              ↓
           domain/logic     SnapshotCache
```

- **DTOs** match the JSON. **Domain models** use `int` paise and `CalendarDate`. Repositories convert between them; DTOs never reach a bloc.
- **`domain/logic`** holds pure functions only. All money maths lives here, not in blocs or widgets.
- **Repositories** throw `ApiException` and nothing else.

## BLoC rules

- Use a `Bloc` when events can overlap or arrive from outside (lists, forms, live updates). Use a `Cubit` for simple values (theme, selected tab).
- Events are past-tense facts: `HomeStarted`, `ExpenseDeleteRequested`, `HomeRefreshRequested`.
- Events and states are `sealed` or `final` classes with `Equatable`. Handle states with an exhaustive `switch`.
- Blocs do not hold a `BuildContext`, navigate, or show snackbars. Use `BlocListener` for that.
- Blocs do not depend on other blocs. They share data through repository streams.
- Choose a transformer on purpose: `droppable()` for submits, `restartable()` for loads and username checks, `sequential()` for the simplify toggle.
- Provide a bloc at the lowest level that needs it. Only `AuthBloc` and `ThemeCubit` are app-wide.

### State shape for screens with data

Keep old data on screen while refreshing. Do not go back to a full-screen spinner.

```dart
enum LoadStatus { initial, loading, ready, failure }

final class SplitState extends Equatable {
  const SplitState({
    this.status = LoadStatus.initial,
    this.groups = const [],
    this.expenses = const [],
    this.isStale = false, // showing cached data
    this.error,
  });

  final LoadStatus status;
  final List<Group> groups;
  final List<Expense> expenses;
  final bool isStale;
  final String? error;

  @override
  List<Object?> get props => [status, groups, expenses, isStale, error];
}
```

Show the full-screen error only when there is no data at all. Otherwise keep the data and show a banner.

### Blocs to build

| Bloc | Responsibility |
|---|---|
| `AuthBloc` | Session: `unknown`, `authenticated(user)`, `unauthenticated(reason?)` |
| `LoginBloc`, `SignupBloc` | Form state, username check, code request, resend timer, submit |
| `HomeBloc` | Expenses, categories, budgets, selected month, budget-only filter |
| `TransactionFormBloc` | Add/edit expense and income, add split |
| `BudgetBloc` | Budget list, create, delete |
| `SplitBloc` | All groups and their expenses; derived balances and totals |
| `GroupFormCubit` | Create group, add members |
| `SettleUpCubit` | Record a settlement |
| `FriendsBloc` | Friends, incoming, outgoing, send / accept / reject |
| `AnalyticsBloc` | Selected month, range (3/6/12), server analytics |
| `ThemeCubit` | `system`, `light`, `dark` |

## Sharing data between screens

`ExpenseRepository` and `GroupRepository` are singletons that each keep the latest value and expose a broadcast `Stream`. On subscribe, a bloc first reads the current value, then listens. After any successful write, refetch from the server and emit. Home, Split and Analytics then update together.

Do not patch lists by hand after a write. The only optimistic update in v1 is the simplify-debts switch.

| Repository | Loads from |
|---|---|
| `ExpenseRepository` | `GET /expenses` (everything; there is no paging) |
| `GroupRepository` | `GET /split/overview` |

An expense write must refresh **both**.

## Configuration

Pass with `--dart-define`; never hard-code in feature code.

```bash
flutter run --dart-define=API_URL=http://10.0.2.2:3001
```

| Target | `API_URL` |
|---|---|
| Android emulator, local backend | `http://10.0.2.2:3001` |
| iOS simulator, local backend | `http://localhost:3001` |
| Real phone, local backend | `http://<computer LAN IP>:3001` |
| Production | `https://api-dekhkar.prjly.org` |

Plain `http` needs a cleartext exception in the **debug** Android manifest and iOS config only. Derive the socket URL by replacing `http` with `ws` at the start.

## HTTP client

- Connect timeout 15 s, receive timeout 30 s.
- Send `Authorization: Bearer <token>` on `/api/_private/` calls.
- Turn every failure into `ApiException(message, statusCode, kind)` where `kind` is `network`, `timeout`, `unauthorized`, `validation` (other 4xx) or `server` (5xx).
- Message: the body's `error` if it is JSON, then `message`, then a generic text. Unknown routes return plain text, so do not assume JSON.
- For `server` errors show "Something went wrong. Please try again." The body can contain raw database text.
- Network message: "Cannot reach the server. Check your connection."
- Do not log headers or auth request bodies.

## Session and token refresh

- A token lasts **30 days** and can be refreshed until **30 days after it expires**. There is no separate refresh token.
- Store the token and the user JSON in secure storage. There is no "get me" endpoint, so the stored user is the only copy; update it from every refresh response.
- Start-up: no token → `/welcome`. Token present → go to Home at once, even offline. Let the first 401 trigger a refresh.

On a 401 from a private call:

1. If this request was already retried, fail.
2. If a refresh is running, wait for it. Run only **one** refresh at a time.
3. `POST /api/_public/v1/users/refresh` with `{"token": "<old>"}` using a separate Dio without this interceptor.
4. Success: save the new token and user, then repeat the original request once. This is safe for POST too, because a 401 means nothing was saved.
5. Refresh returns 400 or 401: clear the session and emit `unauthenticated("Your session has expired. Please log in again.")`.
6. Refresh fails because of **network or 5xx**: keep the session and report a network error. Never log someone out because they are offline.

Logout order: close the socket → clear the cache → clear secure storage → reset repository values → emit `unauthenticated`. The server has no logout endpoint.

`go_router` redirects from the `AuthBloc` stream. Remember the route the user wanted and open it after login.

## Live updates

Connect to `wss://<host>/api/_private/v1/ws` with the `Authorization` header (`IOWebSocketChannel.connect` supports headers). The server also accepts `?token=`, but that can end up in logs.

Messages look like `{"event":"REFETCH_EXPENSES"}` and carry no data. They mean "load again".

| Event | Action |
|---|---|
| `REFETCH_EXPENSES` | Refresh both expense and group repositories |
| `FRIEND_REQUEST_RECEIVED` | Refresh friends, snackbar "You have a new friend request" |
| `FRIEND_REQUEST_ACCEPTED` | Refresh friends. Sent to **both** people, so use the neutral text "You have a new friend" |
| `FRIEND_REQUEST_REJECTED` | Refresh friends, show nothing |

- Debounce refreshes by 500 ms. `REFETCH_EXPENSES` also arrives for your own writes and for friends' personal expenses.
- Ignore unknown events.
- Reconnect after 1, 2, 4, 8, then 15 s, and keep trying while in the foreground. Refresh everything after a reconnect, since events are not replayed.
- Close the socket when the app is paused. On resume, reconnect and refresh.
- Reconnect with the new token after a token refresh.
- The client never sends messages. Dart answers server pings by itself.
- **Nothing is sent** for group created, deleted, member added or removed, or simplify toggled. Pull-to-refresh and refresh-on-resume cover those.

## Offline reading

`SnapshotCache` stores the last good response of each list as one JSON file per user ID in the app support directory: expenses, split overview, friends, friendships, categories, budgets.

- On start, emit cached data with `isStale: true`, then fetch.
- Drop `email` and `phone` of other users before saving.
- If a file cannot be read, delete it and continue.
- Disable write actions with "You need to be online to do this" when a request fails with a network error. Do not build a queue.

## Tests

| Layer | Expectation |
|---|---|
| `domain/logic`, `core/money`, `core/dates` | Every test vector in `04-domain-rules.md` |
| DTOs | Parse the sample JSON in `03-api.md`, including `null` lists |
| Auth interceptor | Single refresh for parallel 401s; network failure keeps the session |
| Blocs | `bloc_test` for success, failure, and refresh keeping old data |
| Widgets | Split form, settle up, friend request rows, empty and error states |
