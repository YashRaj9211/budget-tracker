# 07. Build plan

Work in order. Each milestone ends with passing `dart format .`, `flutter analyze` and `flutter test`, and is checked on Android and iOS in light and dark mode.

## Milestones

### M0. Foundation
- [ ] Project, packages, folders, `--dart-define` config
- [ ] Theme, colors, fonts, shared widgets
- [ ] `ApiClient`, `ApiException`, token store, snapshot cache
- [ ] Router with five-tab shell and auth redirect

Done when: the app shows five empty tabs in both themes and `GET /ping` works.

### M1. Domain logic
- [ ] Money, amount maths, calendar dates
- [ ] Split maths, group balances, debts
- [ ] Feed mapping, budget maths, analytics, category suggestions

Done when: every test vector in `04-domain-rules.md` passes. No UI needed.

### M2. Auth
- [ ] Welcome, login, code login, sign-up
- [ ] Session restore, refresh on 401, logout

Done when: five parallel requests with an expired token cause exactly one refresh, and being offline never logs the user out.

### M3. Home
- [ ] Expense, category and budget repositories
- [ ] Month switcher, budget card, snapshot, day list
- [ ] Add, edit, delete and view personal expenses and income
- [ ] Budget settings

Done when: totals match the web app for the same account.

### M4. Friends
- [ ] Send, accept, reject, lists with received and sent

Comes before Split because groups can only contain friends.

### M5. Split
- [ ] Groups, create group, add members
- [ ] Group detail, balances, simplify switch
- [ ] Add split from Home and from a group, all four methods
- [ ] Settle up, expense detail, settle one share
- [ ] Delete expense, leave group, delete group

Done when: all scenarios below pass with two accounts.

### M6. Live updates and offline reading
- [ ] Socket with reconnect and app lifecycle
- [ ] Cached start, offline banner

### M7. Analytics and Profile
- [ ] Four analytics tabs
- [ ] Profile, theme, logout

### M8. Release readiness
- [ ] Accessibility: labels, contrast, text scaling, touch targets
- [ ] App icon, splash, name, version
- [ ] Release builds use `https` only and print no logs
- [ ] Store blockers below resolved

## Two-account test scenarios

Use accounts A and B on two phones.

1. A adds B by username. B sees it live and accepts. Both lists update.
2. A creates a group with B. B pulls to refresh and sees it.
3. A adds ₹100 split equally. B sees "you owe ₹50" without refreshing.
4. A adds ₹100 with exact amounts 10 / 90. List, detail and balances show 90 for B, not 50.
5. A adds ₹100 paid by B. The balance moves the right way.
6. B settles up the full amount. Both see "settled up", and B can leave the group.
7. B settles one share only. Other debts stay the same.
8. B tries to leave with a debt and sees the server message.
9. B does not see Delete group. A deletes it and the expenses remain on Home.
10. Settlements never change "Spent" on Home or Analytics.
11. Log out of A and into B on one phone. Nothing from A is visible, also offline.
12. Turn on airplane mode and open the app. Saved data shows; adding an expense gives a clear error.
13. Set the phone to a US time zone and add an expense for today. The web app shows the same date.

## Local backend

Needs Go and PostgreSQL. From the main repository:

```bash
cd backend
go run ./cmd/migrate
go run ./cmd/seed
go run main.go
```

`backend/.env` needs `DATABASE_URL`, `JWT_SECRET`, `ENV=local` and `PORT=3001`. The seed adds about six months of demo data; its logins are in the comment at the top of `backend/cmd/seed/main.go`. Use a local database, because sign-up and friend requests send real email when email is configured. Every route is documented and runnable in the Bruno collection in `bruno/` (open the folder in Bruno, pick `local`, run **Auth > Login**). Use it to check a real response before writing a DTO.

## Backend gaps

The app cannot solve these. Ask the backend owner; do not work around them.

| Gap | Effect | Priority |
|---|---|---|
| **No account deletion endpoint** | Apple and Google both require apps with sign-up to let users delete their account | **Blocks store release** |
| **No privacy policy or support URL found in the repository** | Needed for the store listings | **Blocks store release** |
| Push supports browsers only (Web Push) | No native push until device tokens and FCM/APNs sending exist | After v1 |
| No idempotency key on `POST /expenses` | No safe retry or offline adding | After v1 |
| No profile update or "get me" endpoint | Profile is read-only | After v1 |
| No unfriend, block or cancel request | Wrong requests cannot be withdrawn | Decide before release |
| No group rename, role change or group events | Needs manual refresh | After v1 |
| No paging on `/expenses` and `/split/overview` | Slow for large accounts | Watch |
| Payment account and custom categories not stored | Not available on mobile | After v1 |
| `alertThreshold` is not saved | Fixed at 80% | Low |
| Toggle endpoint flips instead of setting a value | Risky after a timeout | Low |
