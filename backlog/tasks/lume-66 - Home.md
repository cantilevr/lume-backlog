---
id: LUME-66
title: Home
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T17:56:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-65
type: feature
project: lume-console
ordinal: 66000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/pages/home.md; designs #home, #home-read-only, #home-nothing-set, #home-one-account, #skeleton-home

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.

This task closes the slice. Check, in production: the owner invited in slice 1 opens the email's link, is signed in and lands on their account's home; signing out works.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 As an owner, without account:details:change, nothing set yet, and in one account only show as designed, in both languages, with the home's skeleton while loading
- [ ] #2 The WhatsApp contact is formatted as +351 912 345 678; "Edit details" links to the details page's address, which LUME-72 builds
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/home.md`, `patterns/features.md`, `data.md`, `access.md`, `language.md`, `accessibility.md`; designs [home](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#home), [home-read-only](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#home-read-only), [home-nothing-set](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#home-nothing-set), [home-one-account](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#home-one-account), [skeleton-home](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#skeleton-home).

```mermaid
flowchart TB
  route["$accountId/index.tsx: head 'Home · {account} · lume', pendingComponent HomeSkeleton, component HomePage"]
  page["features/account/pages/home-page.tsx"]
  header["ui/ PageHeader: image slot, title h1, actions"]
  logo["AccountLogo, 64px"]
  edit["Edit details: a link to /settings/details, only with account:details:change"]
  summary["components/account-summary.tsx: ui/ DescriptionList"]
  wa["WhatsApp: libphonenumber-js, +351 912 345 678, or Not set"]
  prod["Products: a Badge each, or No products on yet"]
  skel["HomeSkeleton"]
  route --> page
  page --> uipage["ui/ Page"] --> header
  header --> logo
  header --> edit
  uipage --> summary
  summary --> wa
  summary --> prod
  route -. pending .-> skel
```

- `ui/`: `Page`, `PageHeader`, `DescriptionList` and `DescriptionItem`, as `features.md` lists them; `LogoAvatar` gains a 64px size (agreed).
- `features/account`: `HomePage`, `AccountSummary`, `HomeSkeleton`, and `home.md`'s text in `locales/`. `libphonenumber-js` added.
- "Edit details" shows only when `can('account:details:change')`, and links to `/accounts/{accountId}/settings/details`.
- The tab's title is "Home · {account} · lume" (`accessibility.md`).
- The skeleton is the home route's `pendingComponent`, tested on its own: the home has no call of its own, and switching accounts waits on the account route, which shows the page spinner, so it doesn't show yet (agreed). `data.md` says so.
- In one account only is the shell's, already tested in `account-switcher.test.tsx`.
- End to end: signing in from the email's link lands on the home, its heading the account's name (agreed).
<!-- SECTION:PLAN:END -->
