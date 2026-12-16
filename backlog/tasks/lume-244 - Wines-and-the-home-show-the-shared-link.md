---
id: LUME-244
title: Wines and the home show the shared link
status: Done
assignee: []
created_date: '2026-12-15T00:45:04Z'
updated_date: '2026-12-16T13:41:00Z'
labels:
  - cellar
  - console
milestone: m-3
dependencies:
  - LUME-243
type: feature
project: lume-console
ordinal: 202000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5 of Cellar: Shared catalogue, Console points to the shared link.

Built from lume-console `pages/wines.md` (the line under the title), `pages/home.md` (Cellar's card). Designs: `#wines`, `#wines-no-address`, `#home-cellar`.

Docs to update: doc-4, "Where it's used": Console's shared link.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Under Wines' title and on the home's Cellar card: the link with Copy and Open
- [x] #2 With no address, "Set the shared link to show your published wines." linking Shared link, or "No shared link yet." for someone who can't set it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `pages/wines.md` (the line under the title, `SharedLinkLine`), `pages/home.md` (Cellar's card) and `patterns/features.md`; designs `#wines`, `#wines-no-address`, `#home-cellar`.

- `ui/`: a new inline part for the line, as the designs draw it: the address without its scheme, muted, then Copy and Open as small ghost icon buttons named by their labels, Copy's label becoming "Copied" with a check for 2 seconds (`useCopied`, as `LinkRow` and `CopyableId`), Open a new tab. And an underlined same-tab text link for "Set the shared link…", the app's `Link` through `asChild`.
- `PageHeader`: its line under the title takes a part, not only text, so Wines can put the line there (Details, Languages and Shared link keep passing text). `PageHeaderSkeleton`'s line is `"text"` or `"control"`, a control tall for Wines'.
- `ModuleCard`: an optional body between the figures and the link, for the card's line. `ModuleCardSkeleton` gets a bar for it when the card has one.
- `cellar`: `SharedLinkLine`, in `components/`, given the `accountId`. It reads the account's address from `account`'s `useAccount` (through its `index.ts`). With one, the link `https://cellar.lumeserve.com/<address>`; without one, `sharedLinkNone` linking to `settings/shared-link`, or `sharedLinkNoneReadOnly` without `account:address:claim`. The link is built the same way as Shared link's: `account` exports the prefix it already has, so there's one place that knows Cellar's host.
- Wines: `SharedLinkLine` under the title; `WinesSkeleton` gets the line's bar. Home: `CellarCard` draws `SharedLinkLine` in its body whatever the counts' state (the address is the account's, already loaded); its skeleton gets the line's bar.
- Keys `sharedLinkNone` and `sharedLinkNoneReadOnly` in `cellar`'s locales (`copy`, `copied`, `open` are there already).
- Tests: `SharedLinkLine` (the link with Copy and Open; no address with and without `account:address:claim`; Portuguese); the new `ui/` parts (what Copy and Open do, the link); the Wines page and the Cellar card each test only that the line is there; axe on both pages.
- Docs: `wines.md` (skeleton with the line), `home.md` (the card's line, its skeleton), `features.md` (the new `ui/` parts, `PageHeader`'s line, `ModuleCard`'s body and skeleton).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: both skeletons show a bar for the line (Wines' header, the Cellar card), so nothing shifts when it loads.
- `ModuleCardSkeleton` always has the line's bar: the home draws one skeleton per module and can't know which has a line; Cellar, the only module, does.
- `PageHeader`'s actions sit level with the title when there's no image (Wines' design, `items-start`); beside an image (the home, a wine's page) they stay centred. Only Wines has actions and no image.
- The home's one axe check runs without Cellar, so it doesn't cover the card's line; Wines' axe check covers `CopyableLink`.
- `withoutScheme` moved to `ui/without-scheme.ts`, shared by `LinkRow` and `CopyableLink`; its test is theirs.
- `e2e/shared-link.spec.ts` now finds "Shared link" in the sidebar, as `cellar.spec.ts` finds Wines: the home's card line "Set the shared link…" also matched its name.
- Review: four points, all agreed and fixed: Wines' skeleton line a control tall, not a text bar; the actions level with the title; the page test no longer checks the address, which `SharedLinkLine` owns; one Portuguese test for `SharedLinkLine`, not three.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/70
<!-- SECTION:FINAL_SUMMARY:END -->
