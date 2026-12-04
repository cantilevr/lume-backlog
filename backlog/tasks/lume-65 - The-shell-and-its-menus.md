---
id: LUME-65
title: The shell and its menus
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T16:21:00Z'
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
- [ ] #1 The shell (sidebar and top bar, with the account menu) shows around every page in an account as designed; a page that fails to load shows #page-failed, and a bug in a page #page-bug, inside the shell
- [ ] #2 The person menu signs you out, back to /sign-in, and changes your language through PATCH /identity/me, with the toast when it fails
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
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
