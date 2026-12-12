# Backend security review

- **Date:** 2026-12-12
- **Scope:** the whole Go backend (`backend/`), all 60 routes, plus config, migrations and git history. The current branch changes no backend code, so this covers existing code.
- **Method:** source reading only. Nothing was run or attacked. Each candidate finding got a second, independent check; only those scoring 8/10 or higher are listed as vulnerabilities.
- **Not covered:** live Render settings, real log access, outdated dependencies, denial of service.

> Avoid pushing this file to a public repository until the fixes are deployed.

## Status: all four vulnerabilities fixed in code (2026-12-12)

The findings below describe the code **before** the fixes. The fixes are not live until the backend is deployed and migration `000012_auth_limits` has run.

| # | Fix |
|---|---|
| 1 | A code allows 5 tries, counted atomically, and works once. Code requests are limited to 1 per 30 seconds and 5 per hour per email. Password login allows 10 tries per 15 minutes per email. See `services/auth_limits.go`. |
| 2 | `email` and `phone` are no longer part of the `User` JSON, so no response can expose another user's. Login, signup and refresh still return the signed-in user's own. |
| 3 | The database logger reports only slow and failed queries, without values. Login codes are stored as a keyed hash. Old logs still need clearing by hand. |
| 4 | `PERSONAL` and `INCOME` entries are rejected with 403 unless the payer is the caller, inside a group or not. |

Tests are in `router/security_test.go`, `handlers/authz_test.go` and `database/logger_test.go`. The lower-priority notes are still open, including the leaked Gemini key.

**Known trade-off:** limits are per email, so someone who knows a user's email can use up that user's code requests or password tries and block that sign-in method for a while. Signed-in sessions are not affected.

## Summary

| # | Vulnerability | Severity | Confidence | Who can exploit it |
|---|---|---|---|---|
| 1 | Email login codes can be guessed without limit | **High** | 8/10 | Anyone who knows a user's email |
| 2 | Any user's email and phone can be read from their username | **Medium** | 9/10 | Any signed-in user |
| 3 | Login codes and password hashes are written to server logs | **Medium** | 9/10 | Anyone with log access |
| 4 | Group members can write to another member's private ledger | **Medium** | 8/10 | Any member of a shared group |

No SQL injection, command injection, path traversal, or cross-user access to budgets, salary or savings was found.

---

## Vuln 1: Account takeover by guessing the login code: `backend/handlers/auth_handler.go:300`

* **Severity:** High
* **Category:** `authentication_bypass`
* **Endpoints:** `POST /users/request-otp`, `POST /users/verify-otp` (same flaw in `POST /users/signup`)
* **Description:** The login code has 6 digits and lasts 10 minutes. `VerifyOTP` answers a wrong guess with 400 and records nothing (lines 311-314). The code stays valid, there is no attempts column (`migrations/000003_add_otps.up.sql`), and no route has a limiter. The code alone is enough to sign in.
* **Exploit scenario:** An attacker requests a code for a victim's email, then sends many guesses in parallel. A correct guess returns a 30-day token. If it expires, they request another.

  | Guesses per second | Chance per code | Time to about 50% |
  |---|---|---|
  | 10 | 0.6% | 19 hours |
  | 100 | 6% | 2 hours |
  | 500 | 30% | 20 minutes |

  These figures are calculated, not tested. The victim would receive an email per code. Throttling at Render's edge, if any, is not visible in the repo.
* **Signup variant:** guessing a signup code only lets someone register an email they do not own. Existing accounts are rejected there.
* **Recommendation:** Count failures per code and delete the code after 5. Also limit code requests per email, because a new request would otherwise reset the count.

## Vuln 2: Email and phone exposed without consent: `backend/handlers/friendship_handler.go:116`

* **Severity:** Medium
* **Category:** `data_exposure`
* **Endpoints:** `POST /friendships/send`, `GET /friendships`
* **Description:** `GetFriendships` returns the full `User` object for both sides of every row, including requests that are still pending. `User` includes `email` and `phone` in JSON (`models/models.go:87-92`).
* **Exploit scenario:** A signed-in user sends a friend request to `@someone`, then calls `GET /friendships`. The response contains that person's email, and phone if set, before they accept. The target is notified of the request, but the data is already exposed.
* **Also affected:** these return full users to co-members or split participants: `GET /groups`, `POST /groups`, `GET /groups/:groupId`, `GET /groups/:groupId/members`, `GET /split/overview`, and `POST`, `GET` and `PUT /expenses`.
* **A protection that does not work:** `GetUserExpenses` tries to hide phone with `Omit("Splits.User.phone")` (`expense_handler.go:231`). GORM does not apply `Omit` to preloaded records, so phone is still returned.
* **Recommendation:** Return a small public shape (id, name, username, avatar) everywhere, as `GetFriends` already does.

## Vuln 3: Login codes and password hashes in logs: `backend/database/db.go:23`

* **Severity:** Medium
* **Category:** `sensitive_data_logging`
* **Endpoints:** all that use the database; worst for signup and login codes
* **Description:** The GORM logger runs at `Info`, which prints every SQL statement with its real values to stdout. That includes plaintext login codes (`auth_handler.go:81, 113, 287, 311`), bcrypt password hashes (line 159), push keys, and salary and expense amounts. The production server on Render uses this same path.
* **Exploit scenario:** Someone who can read the logs (a dashboard member, a log service, a shared log file) requests a code for a known email, reads it from the log, and signs in as that user. No database access is needed.
* **Recommendation:** Use `logger.Warn` with `ParameterizedQueries: true`, and store only a hash of each login code. Treat existing logs as sensitive.

## Vuln 4: Writing to another member's private ledger: `backend/handlers/authz.go:214`

* **Severity:** Medium
* **Category:** `authorization_bypass`
* **Endpoints:** `POST /expenses`, `PUT /expenses/:expenseId`
* **Description:** Personal and income entries should only be recorded by their owner, and `authorizeExpense` enforces that at lines 234-240. When a `groupId` is sent, the function returns at line 230 after checking only group membership, so the rule never runs.
* **Exploit scenario:** A member of a shared group sends:

  ```json
  {
    "type": "PERSONAL",
    "amount": "900000",
    "description": "Rent",
    "groupId": "<shared group>",
    "userId": "<victim>"
  }
  ```

  The entry counts in the victim's dashboard, analytics, budget and finance overview. With `INCOME`, it inflates their income in analytics and finance pages. The victim can see and delete the row, and no data is disclosed.
* **Limit on `PUT`:** it works only on expenses the caller may already edit, so a victim's ungrouped entries are safe.
* **Recommendation:** Check `payer == callerID` for every non-`SPLIT` type before the group branch.

---

## How to fix it (short brief)

**Order: 1, 3, 4, 2.** Fixes 3 and 4 are a few lines each. Fix 2 touches the most files.

1. **Login codes**
   - Add an `attempts` column to `otps`. Look the code up by email, not by email and code.
   - On a wrong guess, increase `attempts` in one atomic `UPDATE`. Delete the code at 5.
   - Allow about 1 code per minute and 5 per hour per email. Use the same helper for signup.
   - Add a similar limit to password login, which also has none.
2. **Email and phone**
   - Add a `PublicUser` struct and use it in friendship, group and expense responses.
   - Keep `email` and `phone` only in the signed-in user's own login and refresh responses.
   - First check whether the mobile app reads these fields from other users.
3. **Logs**
   - Set the GORM logger to `Warn` with `ParameterizedQueries: true`.
   - Hash codes before saving them, and clear old logs where possible.
4. **Private ledger**

   ```go
   // in authorizeExpense, before the GroupID check
   if in.Type != models.ExpenseTypeSplit && payer != callerID {
       return forbidden("You can only record personal or income entries for yourself")
   }
   ```

**Tests to add in `router/api_test.go`:** the sixth wrong code fails even if the next one is right; a pending request shows no email or phone; `PERSONAL` and `INCOME` with a `groupId` and another user's `userId` return 403.

---

## Lower-priority notes

Real observations that did not meet the bar for a vulnerability.

| Note | Where | Suggested action |
|---|---|---|
| A Gemini API key was committed in `.env` and pushed (commits `bc9cd61`, `fd712f3`). Whether it still works was not checked. | Git history | Revoke it in Google's console. Removing the file did not remove it from history. |
| Sessions cannot be ended. A leaked token can be renewed indefinitely, and logout only clears the device. (4/10) | `auth_handler.go:351` | Add a token version per user, checked on each request. |
| The web app puts its token in the WebSocket URL, and Gin logs the full URL. (7/10) | `auth_middleware.go:24`, `web/src/api/socketService.ts:56` | Use a short-lived, one-time ticket, or drop query strings from logs. |
| Push subscriptions accept any URL, so the server can be made to call internal addresses. Responses are not returned. Needs two accounts and push keys configured. (7/10, low) | `push_handler.go:36`, `services/push.go:40` | Require https, allow only known push hosts, refuse redirects and private IPs. |
| The server starts with an empty `JWT_SECRET` and only logs a warning. Anyone could then forge tokens. | `main.go:32` | Refuse to start. |
| Code requests and signup reveal whether an email has an account. | `auth_handler.go:57, 266` | Return the same message either way. |
| Raw database errors are returned to clients. | Most handlers | Log the detail, return a generic message. |
| The sender's name is free text and appears in friend-request email subjects, so it can carry a phishing message. | `services/email.go:110` | Limit length and characters. `CreateUserValidatorFn` exists but is never used. |
| There is no unfriend or block endpoint, and a rejected sender can ask again. | `friendship_router.go` | Add both. The `BLOCKED` status already exists. |
| Demo accounts use the password `password`, and the deploy guide shows loading them into the Render database. | `docs/DEPLOY.md:69` | Delete them from production if they were loaded. |

**Design choice to confirm:** any group member or split participant can edit or delete a shared expense, and a person who owes money can mark their own share as paid. Code comments say this is intended.

---

## Endpoint coverage

Private routes are under `/api/_private/v1` and require a valid token. Public routes are under `/api/_public/v1`. "OK" means no vulnerability found.

| Method | Route | Access check | Result |
|---|---|---|---|
| GET | `/ping` (root) | Public | OK |
| POST | `/users/signup` | Public + email code | Vuln 1 (variant), 3 |
| POST | `/users/signup/request-otp` | Public | Vuln 3, note |
| GET | `/users/username-available` | Public | OK |
| POST | `/users/login` | Public + password | No attempt limit, see brief |
| POST | `/users/request-otp` | Public | **Vuln 1, 3** |
| POST | `/users/verify-otp` | Public + email code | **Vuln 1, 3** |
| POST | `/users/refresh` | Signed token | Note |
| GET | `/ws` | Token | Note |
| GET | `/mcp/sse` | Token | OK |
| POST | `/mcp/message` | Token + session owner | OK |
| GET | `/categories` | Token, shared data | OK |
| POST | `/expenses` | Group or friend rules | **Vuln 4**, 2 |
| GET | `/expenses` | Own or participant | Vuln 2 |
| PUT | `/expenses/:expenseId` | Payer, member or participant | **Vuln 4**, 2 |
| PUT | `/expenses/settle/:splitId` | Debtor or payer | OK |
| DELETE | `/expenses/:expenseId` | Payer, member or participant | OK |
| GET | `/dashboard` | Own data | OK |
| GET | `/dashboard/expenses` | Own data | OK |
| GET | `/dashboard/friends` | Own data | OK |
| GET | `/dashboard/graph` | Own data | OK |
| GET | `/dashboard/analytics` | Own data | OK |
| POST | `/groups` | Adds accepted friends only | Vuln 2 |
| GET | `/groups` | Member | Vuln 2 |
| GET | `/split/overview` | Member or participant | Vuln 2 |
| GET | `/groups/:groupId` | Member | Vuln 2 |
| DELETE | `/groups/:groupId` | Admin | OK |
| PUT | `/groups/:groupId/toggle-simplify` | Member | OK |
| GET | `/groups/:groupId/members` | Member | Vuln 2 |
| POST | `/groups/:groupId/members/:userId` | Member + accepted friend | OK |
| DELETE | `/groups/:groupId/members/:userId` | Admin | OK |
| DELETE | `/groups/:groupId/leave` | Member | OK |
| POST | `/friendships/send` | Token | **Vuln 2**, note |
| POST | `/friendships/accept/:friendId` | Receiver | OK |
| POST | `/friendships/reject/:friendId` | Receiver | OK |
| GET | `/friendships` | Either side | **Vuln 2** |
| GET | `/friends` | Own friends, reduced fields | OK |
| GET | `/budgets` | Owner | OK |
| POST | `/budgets` | Owner | OK |
| PUT | `/budgets/:budgetId` | Owner | OK |
| DELETE | `/budgets/:budgetId` | Owner | OK |
| GET | `/salary` | Owner | OK |
| GET | `/salary/active` | Owner | OK |
| POST | `/salary` | Owner | OK |
| PUT | `/salary/:id` | Owner | OK |
| DELETE | `/salary/:id` | Owner | OK |
| GET | `/savings-accounts` | Owner | OK |
| POST | `/savings-accounts` | Owner | OK |
| GET | `/savings-accounts/:id` | Owner | OK |
| PUT | `/savings-accounts/:id` | Owner | OK |
| DELETE | `/savings-accounts/:id` | Owner | OK |
| GET | `/savings-accounts/:id/transactions` | Owner | OK |
| POST | `/savings-accounts/:id/transactions` | Owner | OK |
| DELETE | `/savings-accounts/:id/transactions/:txnId` | Owner | OK |
| GET | `/finance-summary` | Own data | OK |
| GET | `/finance/overview` | Own data | OK |
| POST | `/voice/parse` | Token | OK; text is sent to NVIDIA |
| GET | `/push/vapid-public-key` | Token | OK |
| POST | `/push/subscribe` | Token | Note |
| DELETE | `/push/subscribe` | Owner | OK |

The "OK" rows still pass through the SQL logger in Vuln 3, so their values also reach the logs until that is fixed.

## Checked and found safe

- **SQL injection:** every query uses bound parameters.
- **Token forgery:** only HMAC-signed tokens are accepted, so `alg: none` and key-type confusion fail.
- **Open CORS and WebSocket origin:** sign-in uses a token header, not cookies, so another website cannot act as the user.
- **MCP tools:** the user comes from the token, and sessions are tied to their owner.
- **Extra fields in expense requests:** IDs and nested objects from the client are cleared before saving.
- **Email templates:** `html/template` escapes names in the message body.
- **Login code randomness:** `math/rand` is safely seeded in this Go version. `crypto/rand` is still the better habit.
