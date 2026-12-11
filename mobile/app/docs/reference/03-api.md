# 03. API reference

Taken from the Go handlers on 2026-12-09. Covers only what v1 needs. The Bruno collection in `bruno/` covers every route, with real responses and all error messages, and can run each request against a local server.

- Public base: `{API_URL}/api/_public/v1`
- Private base: `{API_URL}/api/_private/v1`, with `Authorization: Bearer <token>`
- Health check: `GET {API_URL}/ping` → `{"message":"pong"}`

## Conventions

| Topic | Rule |
|---|---|
| Amounts received | Decimal **strings** without trailing zeros: `"100"`, `"33.3"`. Exception: `/dashboard/analytics` returns JSON numbers |
| Amounts sent | Send strings with two decimals: `"33.30"` |
| `expenseDate` | RFC 3339 with a timezone. Always `YYYY-MM-DDT00:00:00.000Z` |
| Budget dates | Sent as `YYYY-MM-DD`, returned as full timestamps |
| Errors | `{"error": "message"}`. 4xx messages are mostly readable; 5xx can contain raw database text |
| Lists | Treat `null` as an empty list |
| Optional fields | Often missing instead of `null` |
| IDs | Opaque strings. Do not parse them |
| Unknown fields | Ignore. Responses may contain empty nested objects, such as `group` inside a member with `"id": ""` |
| Current user | Comes from the token, never from the URL |

## Auth (public)

Success for login, signup, verify-otp and refresh is **200** with:

```json
{
  "token": "<jwt>",
  "user": {
    "id": "user_abc", "email": "a@example.com", "name": "Asha Rao",
    "username": "asha", "tag": "", "phone": null, "avatarUrl": null
  }
}
```

`tag` is legacy and normally empty. Show `@asha`, or `@asha#1234` when a tag exists.

| Method and path | Body | Errors |
|---|---|---|
| `POST /users/login` | `email`, `password` | 400 "Invalid email or password" (**not** 401) |
| `POST /users/request-otp` | `email` | 404 no account, 500 email not sent |
| `POST /users/verify-otp` | `email`, `code` | 400 "Invalid OTP" / "OTP expired", 404 |
| `GET /users/username-available?username=x` | – | Always 200: `{"available": true}` or `{"available": false, "reason": "..."}` |
| `POST /users/signup/request-otp` | `email`, `username` | 400 invalid or email in use, 409 username taken |
| `POST /users/signup` | `name`, `username`, `email`, `password`, `code`, optional `phone` | 400, 409 username taken |
| `POST /users/refresh` | `token` | 400, 401 → log in again |

- Codes have 6 digits, last 10 minutes, and a new request cancels the old one.
- Username: `^[a-z0-9_]{3,20}$`. The server lowercases it.
- Password: at least 6 characters.

## Categories

`GET /categories` → shared list, sorted by name:

```json
[{ "id": "cat_food", "name": "Food", "color": "#8ecae6", "createdAt": "2026-10-01T00:00:00Z" }]
```

Defaults: Food, Travel, Entertainment, Utilities, Shopping, Health, Rent, Groceries, Bills, Other. Do not hard-code the IDs; they can differ between databases.

## Expenses

One table holds personal expenses, income, splits and settlements.

```json
{
  "id": "expense_1",
  "amount": "100",
  "currency": "INR",
  "description": "Dinner",
  "note": "optional",
  "type": "SPLIT",
  "isSettlement": false,
  "includeInBudget": true,
  "expenseDate": "2026-12-09T00:00:00Z",
  "createdAt": "2026-12-09T14:03:11.52Z",
  "updatedAt": "2026-12-09T14:03:11.52Z",
  "userId": "user_payer",
  "categoryId": "cat_food",
  "groupId": "group_1",
  "splits": [
    {
      "id": "split_1", "expenseId": "expense_1", "userId": "user_payer",
      "amount": "33.34", "splitType": "EQUAL", "isPaid": true,
      "user": { "id": "user_payer", "name": "Asha Rao", "username": "asha" }
    }
  ]
}
```

- **`userId` is the payer**, not the person who created the record.
- `type`: `PERSONAL`, `INCOME`, `SPLIT`. Settlements are `SPLIT` with `isSettlement: true`.
- `splitType`: `EQUAL`, `EXACT`, `PERCENTAGE`, `SHARES`. `percentage` is present only for `PERCENTAGE`.

### `GET /expenses`

Every expense where you are the payer or a participant, newest first, with `splits[].user`. Has `categoryId` but **not** the category object, so join it with `/categories`. Optional `?month=YYYY-MM`. v1 loads everything, because Home and Analytics compare months.

### `POST /expenses` → 201

Personal or income:

```json
{
  "type": "PERSONAL", "amount": "250.00", "currency": "INR",
  "description": "Groceries", "categoryId": "cat_groceries",
  "expenseDate": "2026-12-09T00:00:00.000Z", "includeInBudget": true
}
```

Split:

```json
{
  "type": "SPLIT", "amount": "100.00", "currency": "INR",
  "description": "Dinner", "categoryId": "cat_food",
  "expenseDate": "2026-12-09T00:00:00.000Z",
  "groupId": "group_1", "userId": "user_payer",
  "splits": [
    { "userId": "user_payer", "amount": "33.34", "splitType": "EQUAL", "isPaid": true },
    { "userId": "user_b", "amount": "33.33", "splitType": "EQUAL", "isPaid": false },
    { "userId": "user_c", "amount": "33.33", "splitType": "EQUAL", "isPaid": false }
  ]
}
```

Settlement, where B pays Asha ₹33.33:

```json
{
  "type": "SPLIT", "isSettlement": true, "amount": "33.33", "currency": "INR",
  "description": "Settlement: B paid Asha Rao",
  "expenseDate": "2026-12-09T00:00:00.000Z",
  "groupId": "group_1", "userId": "user_b",
  "splits": [{ "userId": "user_payer", "amount": "33.33", "splitType": "EQUAL", "isPaid": false }]
}
```

> In a settlement the one split belongs to the **receiver** and `isPaid` must be **false**. With `true`, the server ignores the payment in its balances and the person cannot leave the group. Use real names in the description, not "You", because everyone sees it.

Server rules:

| Rule | Status |
|---|---|
| `amount` > 0 and at most 9,999,999,999; `description` not blank | 400 |
| `type` and `splitType` valid; `categoryId` exists | 400 |
| Each split amount > 0, each user once, and the sum **equals** `amount` | 400 |
| `SPLIT` without a group needs at least one split; with a group it may have none | 400 |
| Group: you must be a member | 403 |
| Group: payer and all participants must be members | 400 |
| No group: payer and participants must be you or accepted friends, and you must be involved | 403 |

`PERSONAL` and `INCOME` drop any splits. `SPLIT` always counts in the budget. A client-supplied `id` is ignored.

### `PUT /expenses/:id` → 200

**Full replacement**, validated like a create. A missing `note`, `categoryId` or `groupId` is erased and missing `splits` are deleted. Only a missing `expenseDate`, `includeInBudget` and `userId` keep their old values. In v1 use it for `PERSONAL` and `INCOME` only, and send `note` back unchanged.

### `DELETE /expenses/:id` → 200

Permanent. Allowed for the payer, any participant, and any member of the expense's group.

### `PUT /expenses/settle/:splitId` → 200

Marks one share as paid. Uses the **split** ID, no body. Allowed for the person who owes it or the payer; others get 404. Settlements give 400. It cannot be undone.

## Split overview

`GET /split/overview` → `{ "groups": [...], "expenses": [...] }`

The main source for the Split tab. Contains your groups with members, every expense in them (including ones you are not part of), and your non-group expenses. It **also includes your personal and income records**, because they have no group, so filter on `type == "SPLIT"`. Each expense has `user` (the payer) and `splits[].user`.

```json
{
  "id": "group_1", "name": "Goa Trip", "description": "Optional",
  "simplifyDebts": true, "createdAt": "2026-11-01T10:00:00Z",
  "members": [
    {
      "id": "member_1", "groupId": "group_1", "userId": "user_payer",
      "role": "ADMIN", "joinedAt": "2026-11-01T10:00:00Z",
      "user": { "id": "user_payer", "name": "Asha Rao", "username": "asha" }
    }
  ]
}
```

> Do not use `GET /groups/:id` for a group's expenses. When `simplifyDebts` is on, it returns made-up "Simplified Debt" records instead of the real ones.

## Groups

| Method and path | Notes |
|---|---|
| `POST /groups` | Body: `name`, optional `description`, `simplifyDebts`, `memberIds`. Returns **200** with the group. Members must be accepted friends (400). You become `ADMIN`. Send `simplifyDebts: true`; the server default is false |
| `POST /groups/:groupId/members/:userId` | Any member can add **their own** accepted friend. 403 if not a friend, 400 if already in |
| `DELETE /groups/:groupId/members/:userId` | Admin only (403). Does **not** check balances. Not used in v1 |
| `PUT /groups/:groupId/toggle-simplify` | No body. **Flips** the value and does not return it. Any member. Never send twice |
| `DELETE /groups/:groupId/leave` | 400 unless your balance in the group is exactly 0. If the last admin leaves, the oldest member becomes admin |
| `DELETE /groups/:groupId` | Admin only (403). Permanent. Its expenses **survive** as non-group expenses |

There is no endpoint to rename a group or change roles.

## Friends

`GET /friends` → accepted friends. `user_id` repeats `id`; use `id`.

```json
[{ "id": "user_b", "user_id": "user_b", "name": "Bilal", "username": "bilal", "tag": "" }]
```

`GET /friendships` → all records, both directions:

```json
[{
  "id": "friend_1", "userId": "user_receiver", "friendId": "user_sender", "status": "PENDING",
  "createdAt": "2026-12-01T10:00:00Z",
  "user": { "id": "user_receiver", "name": "Asha Rao", "username": "asha" },
  "friend": { "id": "user_sender", "name": "Bilal", "username": "bilal" }
}]
```

> **`userId` / `user` is the receiver. `friendId` / `friend` is the sender.**

| Case (status `PENDING`) | Meaning | Show | Actions |
|---|---|---|---|
| `userId == me` | Incoming | `friend` | Accept, Reject |
| `friendId == me` | Outgoing | `user` | None |

| Method and path | Notes |
|---|---|
| `POST /friendships/send` | Body `{"identifier": "email or username"}`; a leading `@` is fine. 404 not found, 400 yourself, 409 request exists or already friends |
| `POST /friendships/accept/:friendId` | Pass the **sender's user ID**, not the friendship ID |
| `POST /friendships/reject/:friendId` | Same. Deletes the request, so it can be sent again |

There is no endpoint to unfriend, block or cancel a sent request.

## Budgets

| Method and path | Notes |
|---|---|
| `GET /budgets` | Newest start date first |
| `POST /budgets` | Body: `id` (a UUID you create), `amount`, `startDate`, `endDate`. 201 new, 200 if that `id` exists, so repeating it with the same `id` is safe |
| `DELETE /budgets/:id` | 200 |

```json
{ "id": "uuid", "userId": "user_1", "amount": "20000", "period": "MONTHLY",
  "startDate": "2026-12-01T00:00:00Z", "endDate": "2026-12-31T00:00:00Z" }
```

`period` is always `MONTHLY` in practice; use the dates. The server does not check that the end is after the start, or that budgets do not overlap.

## Analytics

`GET /dashboard/analytics?months=6` with 1 to 12 months. Amounts here are **numbers** in rupees; convert with `(value * 100).round()`.

```json
{
  "months": 6,
  "trend": [{ "month": "2026-12", "label": "Dec", "personal": 4200.5, "shared": 1800, "lent": 950, "income": 50000, "spent": 6000.5 }],
  "categories": [{ "categoryId": "cat_food", "name": "Food", "color": "#8ecae6", "amount": 2100 }],
  "groups": [{ "groupId": "group_1", "name": "Goa Trip", "amount": 1800, "total": 5400 }],
  "comparison": { "thisMonth": 6000.5, "lastMonth": 5100, "changePercent": 17.66 }
}
```

- `trend` runs oldest to newest and includes empty months. `spent` = `personal` + `shared`.
- `categories` can include "Uncategorised" with an empty ID and color.
- In `groups`, `amount` is your share and `total` is the whole group.
- `changePercent` is 0 when `lastMonth` is 0. Show "New" in that case, not "0%".
- Settlements are never counted as spending.

## Do not use

`/dashboard`, `/dashboard/expenses` and `/dashboard/graph` group by creation date instead of expense date or count settlements as spending, so they will not match the rest of the app. All finance routes in `01-scope.md` are out of scope.
