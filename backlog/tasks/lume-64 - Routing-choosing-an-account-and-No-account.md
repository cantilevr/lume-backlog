---
id: LUME-64
title: Routing, choosing an account, and No account
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T13:29:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-87
type: feature
project: lume-console
ordinal: 62600
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/patterns/routing.md, errors.md; pages/choose-account.md, no-account.md; designs #choose-account, #no-account, #skeleton-accounts, #account-no-access, #account-failed

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.

The account's query lives in `platform/access` (agreed), since `useAccess` (LUME-63) reads it too; `features/account`'s `useAccount` uses it.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 / sends you to your account's home when you're in one; when you're in several, to the last one you opened in this browser if you're still in it, otherwise /accounts; to No account when you're in none. The last account is kept in localStorage, and clearing it on sign-out is checked by a unit test until LUME-65 adds sign-out
- [ ] #2 The choose-account page and No account show as designed, in both languages, with the accounts' skeleton while loading; a test covers the picker with two accounts
- [ ] #3 The account's own load shows "No access to this account" on 403, 404 or a bad id, and "This account couldn't load" with "Try again" on no answer or a 5xx
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/patterns/routing.md`, `errors.md`, `data.md`; `pages/choose-account.md`, `no-account.md`; designs [choose-account](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#choose-account), [no-account](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#no-account), [skeleton-accounts](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#skeleton-accounts), [account-no-access](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#account-no-access), [account-failed](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#account-failed).

```mermaid
flowchart TB
  subgraph signedIn["_signedIn: loads you (spinner)"]
    index["/ : sends you on; No account when you're in none"]
    accounts["/accounts : choose an account; skeleton while your accounts load"]
    subgraph acct["/accounts/$accountId : loads the account (platform/access accountQuery), remembers it<br/>bad id, 403, 404 → No access to this account · no answer, 5xx → This account couldn't load"]
      home["/ : the home, empty until LUME-66"]
    end
  end
```

- `@cantilevr/lume-api-client` to 1.4.1 (agreed), for `getAccount`, `listMyAccounts` and the account's permissions.
- `platform/access/account-query.ts`: `accountQuery(accountId)` (agreed: platform owns it, since `useAccess` reads it in LUME-63); `features/account/api/use-account.ts`'s `useAccount` reads it.
- `features/account/api/use-my-accounts.ts`: `myAccountsQuery()` follows `next`, 200 at a time, into one list under Orval's key, in the API's order: the API sorts by name, so Console doesn't (agreed).
- `_signedIn` loads only you; `/` and `/accounts` load your accounts in their loaders, and `/accounts` shows the accounts' skeleton as its pending component (agreed, so the skeleton can show). Failing to load them is still "Couldn't reach lume", from `_signedIn`'s error page.
- `/`: one account → its home; several → the last opened, if still yours, else `/accounts`; none → `NoAccountPage`. `/accounts`: one → its home, none → `/`.
- `features/account/storage/last-account.ts` (agreed: a `storage/` folder for what a feature keeps in this browser): `lume.lastAccount` in `localStorage`, set by the account route once the account has loaded; `forgetLastAccount()` for LUME-65's sign-out, unit-tested now.
- `app/routes/_signedIn/accounts/$accountId.tsx`: an id that isn't a UUID is refused before any call (`schemas.GetAccountParams`); 403, 404 and a bad id show "No access to this account", no answer or a 5xx "This account couldn't load" with "Try again" (reruns the loader) and the reference when there's one; both without the shell, neither sent to Sentry. `$accountId/index.tsx` draws nothing until LUME-66.
- The bar outside the shell (lume and your email) on choose-account, No account and both account pages; Sign out comes with LUME-65 (agreed).
- Builders: `anAccount()`, `aPageOf()`, `anOwner()`.
- Tests: `/`'s routing per case, the last account kept and forgotten, the picker with two accounts, No account, the skeleton, both languages, the account route's failures, accessibility per page.
<!-- SECTION:PLAN:END -->
