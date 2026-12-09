# Divvit mobile (Flutter): agent instructions

You are building the Flutter app for **Divvit**, a budget tracker with Splitwise-style bill splitting. The Go backend and a React web app already exist. The app is a client of the existing backend: do not build a new one.

State management is **BLoC** (`flutter_bloc`). Currency is INR only.

## Read before coding

| File | Read it when |
|---|---|
| `docs/01-scope.md` | Always. What ships in v1, what does not, and web bugs you must not copy |
| `docs/02-architecture.md` | Always. Folders, layers, BLoC rules, auth, live updates |
| `docs/03-api.md` | Any networking or DTO work |
| `docs/04-domain-rules.md` | Anything with money, dates, splits, balances, budgets or charts |
| `docs/05-screens.md` | Building a screen |
| `docs/06-design-system.md` | Any widget |
| `docs/07-build-plan.md` | Picking the next task and checking it is done |

If these files disagree with the web code, these files win for product behaviour. If they disagree with the **Go handlers**, the handlers win: stop and report it. `backend/openapi.yaml` is incomplete (no OTP, refresh, budget or push routes), so do not generate a client from it.

## v1 scope in one line

Auth, **Home, Split, Friends, Analytics, Profile**, plus Budget settings opened from Home. **No Finance page**: no salary, savings, payment methods, or links to them.

## Rules that must never be broken

1. **Money is integer paise** (`int`) in every model, bloc and calculation. Never use `double` for money. Convert only when parsing JSON and when displaying or sending.
2. **Parse amounts as decimal strings.** The server sends `"100"`, `"33.3"` and `"33.34"`. `"33.3"` is 3330 paise.
3. **Expense dates are calendar dates**, sent as UTC midnight with a `Z`: `2026-12-09T00:00:00.000Z`. A date-only string or a local `toIso8601String()` gets a 400.
4. **Identify people by user ID**, never by name. "You" is a display label only.
5. **Use the real `splits[].amount`** from the server. Never recompute shares as an equal split.
6. **`PUT /expenses/:id` replaces the whole expense.** Send every field or you erase data.
7. **Never auto-retry a POST** that timed out. The server has no idempotency keys, so a retry can create a duplicate.
8. **Widgets never call Dio or repositories.** Widget → Bloc → Repository → ApiClient.
9. **The token lives in secure storage only**, and never appears in logs.
10. **Clear all user data on logout** and before loading data for a newly signed-in user.

## How to work

- Take one milestone from `docs/07-build-plan.md` at a time, in order.
- Write the pure functions in `docs/04-domain-rules.md` with their test vectors **before** the UI that uses them.
- Every screen handles loading, empty, error with retry, and loaded states.
- Do not add a package that is not listed in `docs/02-architecture.md` without asking.
- Do not invent endpoints or fields. If the API cannot do something, check "Backend gaps" in `docs/07-build-plan.md` and ask.
- Develop against a local backend. Never create test data in production.

Before calling a task done, run all of these and fix every problem:

```bash
dart format .
flutter analyze
flutter test
```
