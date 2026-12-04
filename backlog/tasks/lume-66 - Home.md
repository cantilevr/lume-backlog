---
id: LUME-66
title: Home
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T18:19:00Z'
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
- [x] #1 As an owner, without account:details:change, nothing set yet, and in one account only show as designed, in both languages, with the home's skeleton while loading
- [x] #2 The WhatsApp contact is formatted as +351 912 345 678; "Edit details" links to the details page's address, which LUME-72 builds
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `PageHeader` and `DescriptionList` each come with a skeleton in `ui/` (`PageHeaderSkeleton`, `DescriptionListSkeleton`), as `ChoicePage` does, since pages pass no `className`; `HomeSkeleton` is made of them.
- `DescriptionItem` takes `isPlaceholder`, which mutes "Not set" and "No products on yet" as the design does.
- The tab's title reads the account's name from the cache, through `account`'s `accountName`, with the route's `match.context.queryClient`: `head`'s `matches` are typed to the home's own route only.
- The route passes `accountId` to `HomePage`, as `$accountId.tsx` does to `AccountShell`.
- Switching accounts with a slow API was tried before planning: the account route's `PageSpinner` replaces the shell, so the home's skeleton can't show there (agreed: wire it, test it alone; `data.md` says so).
- Checked by hand in a dev server against a stub API: the owner and nothing-set states match #home and #home-nothing-set.
- After a fresh-context review: `libphonenumber-js` pinned like every other dependency; `home.md`'s nothing-set row names `AccountLogo` as the owner of the initials, already tested in `account-logo.test.tsx`; the page's tests no longer check its parts' states.
- Left as is: the design's home has no top padding while its skeleton and the details page do; `Page` follows the skeleton and details (`py-4`), so the home sits 16px lower than #home. `PageHeader`'s `h1` takes no focus yet; it will when the root route moves focus to the heading (`accessibility.md`).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/13
<!-- SECTION:FINAL_SUMMARY:END -->
