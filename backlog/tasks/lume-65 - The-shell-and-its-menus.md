---
id: LUME-65
title: The shell and its menus
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T17:45:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-63
type: feature
project: lume-console
ordinal: 65000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/patterns/shell.md, language.md; designs #account-menu, #person-menu, #toast-language, #page-failed, #page-bug; patterns/errors.md

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The shell (sidebar and top bar, with the account menu) shows around every page in an account as designed; a page that fails to load shows #page-failed, and a bug in a page #page-bug, inside the shell
- [x] #2 The person menu signs you out, back to /sign-in, and changes your language through PATCH /identity/me, with the toast when it fails
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/patterns/shell.md`, `language.md`, `errors.md`; designs [account-menu](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#account-menu), [person-menu](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#person-menu), [toast-language](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#toast-language), [page-failed](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#page-failed), [page-bug](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#page-bug).

```mermaid
flowchart TB
  acct["$accountId: loads the account and your accounts, draws AppShell"]
  shell["app/shell: AccountSwitcher, Nav (Home, Settings > Details), PersonMenu, TopBar breadcrumb"]
  outlet["Outlet: the page"]
  pe["PageError, the router's default errorComponent, inside the shell"]
  acct --> shell --> outlet
  outlet -. "a child route fails" .-> pe
  pe --> na["NoAccess: No access"]
  pe --> pf["a LumeApiError: page-failed, Try again, reference"]
  pe --> pb["anything else: page-bug, Reload, to Sentry"]
  pe --> so["401: nothing, the session handler moves you"]
```

- `ui/app-shell.tsx`: shadcn's `sidebar-07` as slots; starts open with a mouse and collapsed on touch unless shadcn's sidebar cookie says otherwise.
- `app/shell/`: the account menu (your accounts, the current one ticked, All accounts; only a label with one account), Home, Settings > Details, your menu (language ticked, Sign out), and the top bar's breadcrumb, built from each route's `staticData`.
- The `$accountId` loader loads your accounts with the account; the list failing shows "This account couldn't load", as the account's own load does (agreed).
- The details route is stubbed now, with its `needs(account:accounts:view)` and breadcrumb, and an empty page; LUME-72 fills it (agreed).
- `identity/api/use-change-my-language.ts`: switches at once, `PATCH /identity/me`, its answer replaces you; on failure switches back and shows the toast, text in `identity` (agreed). A choice while one is in flight is ignored; a 401 shows no toast.
- `identity/api/use-sign-out.ts`: `DELETE /identity/sessions/current`, then the cache, Sentry's user and the last account cleared, and `/sign-in`, whatever the call answered. Its mutation is marked so the 401 handler leaves it alone (agreed).
- `PageError` gains page-failed (title, "Check your connection and try again.", Try again, the reference) and page-bug (Reload, reported to Sentry).
- Docs: `access.md`'s "until LUME-65" notes go; `shell.md`, `errors.md` and others follow the code.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- shadcn's sidebar needs a `TooltipProvider` for its collapsed tooltips; `AppShell` holds one.
- The sidebar is the `navigation` landmark (`axe` asked for its header and footer to be in one); the page and the top bar are in `main`, as shadcn's `SidebarInset` gives.
- Whether the sidebar starts collapsed reads `data-pointer` on `<html>`, which `platform/document` already keeps, rather than its own media query; shadcn's cookie wins once you've chosen.
- The SidebarTrigger and the rail carry `toggleSidebar`'s text, in place of shadcn's English "Toggle Sidebar".
- `LogoAvatar` now takes the name and works out the initials itself, at 24, 32 or 40px, so the shell can show your initials as it does an account's; `initialsOf` moved there from `AccountLogo`.
- The language and account choices are Radix radio items (`menuitemradio`), so the tick is `aria-checked`. The tick on the language follows i18next, so it moves at once, before the API answers.
- The language toast has a fixed id, `language-failed`, so repeated failures show one.
- The breadcrumb's place comes from each route's `staticData.place`, typed through TanStack Router's `StaticDataRouteOption`.
- `useAccount` and `loadMyAccounts` are new in `features/account`; `useChangeMyLanguage` and `useSignOut` in `features/identity`.
- A collapsed sidebar showed the first letter of "Settings" beside its icon: the 36px control height leaves room the label wasn't clipped from. Its label truncates now.
- `PageError` reports a bug to Sentry from an effect; Sentry's default `Dedupe` integration drops the second report `StrictMode` makes.
- Tests drive the menus with the keyboard: in jsdom a click on a Radix submenu's item closes the submenu before it selects.
- Checked by hand against the designs in a built Console with a stubbed API: the account menu, your menu, the language toast, and the sidebar collapsed on the details page.
- After a fresh-context review:
  - On a phone the sidebar is a sheet, and it stayed open after you chose a link. `AppShell` takes `placeKey`, the address, and closes the sheet when it changes. Tested in `test/ui/app-shell.test.tsx`.
  - Choosing the language you already have sends nothing.
  - A 401 while saving your language now switches back too, so `lume.language` keeps the language you have.
  - New tests: the 401 handler leaving `endsSession` alone (`session.test.ts`, `query-client.test.ts`), `reportBug` (`sentry.test.ts`), and a choice made while one is still saving.
  - `data.md` and `errors.md` now say signing out is the exception to the 401 rule. `shell.md` says the sidebar cookie lasts seven days.
  - Agreed: when signing out gets a 5xx or no answer you're still signed in, so you stay where you are with the toast "Couldn't sign you out. Try again." (`identity`'s `signOutFailed`). Before, `/sign-in` saw you signed in and sent you back to the account. Only a success or a 401 signs you out.
  - Agreed: below 768px wide shadcn's sidebar is a sheet. The designs cover only a laptop and a landscape tablet, so the phone isn't designed; Console keeps shadcn's sheet, named "Menu" (`shell`'s `menu`) and marked as the navigation landmark, and `shell.md` says so.
  - Left as is: a bug outside the shell (in the shell itself, or on `/accounts`) reaches the root and shows `PageError`'s page-bug without the shell, where before it showed the router's raw error.
  - Left as is: the account menu keeps the API's order by name (`shell.md`). The design's sample data lists the current account first.
- Docs updated in this pull request: `shell.md`, `errors.md`, `access.md`, `routing.md`, `features.md`, `language.md`, `testing.md`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/12
<!-- SECTION:FINAL_SUMMARY:END -->
