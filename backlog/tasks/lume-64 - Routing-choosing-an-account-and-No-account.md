---
id: LUME-64
title: Routing, choosing an account, and No account
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T13:51:00Z'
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
- [x] #1 / sends you to your account's home when you're in one; when you're in several, to the last one you opened in this browser if you're still in it, otherwise /accounts; to No account when you're in none. The last account is kept in localStorage, and clearing it on sign-out is checked by a unit test until LUME-65 adds sign-out
- [x] #2 The choose-account page and No account show as designed, in both languages, with the accounts' skeleton while loading; a test covers the picker with two accounts
- [x] #3 The account's own load shows "No access to this account" on 403, 404 or a bad id, and "This account couldn't load" with "Try again" on no answer or a 5xx
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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
- `_signedIn` loads only you; `/` and `/accounts` load your accounts in their loaders, and `/accounts` shows the accounts' skeleton as its pending component (agreed, so the skeleton can show). Failing to load them is still "Couldn't reach lume", from each route's `UnreachableFailure`.
- `/`: one account → its home; several → the last opened, if still yours, else `/accounts`; none → `NoAccountPage`. `/accounts`: one → its home, none → `/`.
- `features/account/storage/last-account.ts` (agreed: a `storage/` folder for what a feature keeps in this browser): `lume.lastAccount` in `localStorage`, set by the account route once the account has loaded; `forgetLastAccount()` for LUME-65's sign-out, unit-tested now.
- `app/routes/_signedIn/accounts/$accountId.tsx`: an id that isn't a UUID is refused before any call (`schemas.GetAccountParams`); 403, 404 and a bad id show "No access to this account", no answer or a 5xx "This account couldn't load" with "Try again" (reruns the loader) and the reference when there's one; both without the shell, neither sent to Sentry. `$accountId/index.tsx` draws nothing until LUME-66.
- The bar outside the shell (lume and your email) on choose-account, No account and both account pages; Sign out comes with LUME-65 (agreed).
- Builders: `anAccount()`, `aPageOf()`, `aPerson()`, `anOwner()`; `renderRoute`'s `as` becomes a `Person` (`{ me, accounts }`), answering you, your accounts and each account.
- Tests: `/`'s routing per case, the last account kept and forgotten, the picker with two accounts, No account, the skeleton, both languages, the account route's failures, accessibility per page.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: `_signedIn` loads only you; `/` and `/accounts` load your accounts, so `/accounts` can show its skeleton. The routes take `UnreachableFailure` (in `platform/errors/unreachable-page.tsx`) for "Couldn't reach lume" when your accounts can't load.
- Agreed: Sign out isn't on the bar or on No account yet; LUME-65 adds both with sign-out, and calls `forgetLastAccount()` (exported from `features/account`).
- Agreed: the API sorts your accounts by name (Portuguese collation), so Console keeps the order it's given.
- Agreed: `features/account/storage/` for what a feature keeps in this browser.
- `loadAccount` remembers the account once it has loaded, so an account you're not in is never remembered. It refuses an id that isn't a UUID itself (`NotAnAccountId`), before any call.
- The account route's error page handles only its own failure, as `_signedIn`'s does; a 401 shows nothing while the session handler sends you to `/sign-in?ended`.
- `/accounts/$accountId/` exists and draws nothing until LUME-66 builds the home.
- Client 1.4.1 adds `paging.cursor.invalid` and `paging.limit.invalid`. Console sends only the API's own cursors, 200 at a time, so only a bug in Console can cause them: they join the codes that share `consoleBug` and go to Sentry, and `errors.md` lists them.
- New `ui/` components, since pages hold no HTML or classes: `BarPage` (the bar outside the shell), `ChoicePage`, `ChoiceList`, `Choice`, `ChoicePageSkeleton`, `LogoAvatar`; `PageMessage` takes `isPageTitle`, for an `h1` inside the bar's `main`. `Choice` wraps each item in a `listitem`, since `ItemGroup` is a `list`.
- `account` gains a namespace; `platform`'s gains `lume`, every product's name by its key, and the account pages' text from `errors.md`. "Your accounts", the tab's title, is `account`'s `yourAccounts`, added to `choose-account.md`.
- `test/setup.ts` clears `localStorage` after each test.
- The end-to-end sign-in test now lands on the owner's account, `/accounts/{id}`, since `/` sends a person in one account to its home.
- After a fresh-context review:
  - "Go to your accounts" could loop: with the last account remembered and still in the cached list, `/` sent you straight back to the account that refused you. `loadAccount` now forgets the last account and drops the cached list when the account refuses you, so `/` reads the list again. A test covers it, and fails without the fix.
  - An account's initials were read out as part of each choice's link name; `LogoAvatar`'s fallback is `aria-hidden`, since the name is beside it.
  - The bar's muted colour moved from the wrapper to the email, as the design has it, so LUME-65's Sign out isn't muted.
  - New tests: `/` when your accounts can't load; a 401 as the account reloads goes to `/sign-in?ended`.
  - `useAccount` and the `myAccountsQuery` export are gone until LUME-66 needs them.
  - Left as is: a 401 on your accounts before `GET /identity/me` has answered shows nothing from `UnreachableFailure`, but `_signedIn`'s own load of you gets the same 401 and sends you to `/sign-in`. `LogoAvatar`'s image has square corners (`rounded-md`), where the design's image keeps `rounded-full` inside its square frame; I took that for a slip in the design.
- Console's docs are updated in this pull request: `routing.md`, `errors.md`, `data.md`, `features.md`, `testing.md`, `shell.md`, `pages/choose-account.md`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/10
<!-- SECTION:FINAL_SUMMARY:END -->
