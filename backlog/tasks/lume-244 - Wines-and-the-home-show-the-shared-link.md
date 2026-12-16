---
id: LUME-244
title: Wines and the home show the shared link
status: In Progress
assignee: []
created_date: '2026-12-15T00:45:04Z'
updated_date: '2026-12-16T13:27:00Z'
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
- [ ] #1 Under Wines' title and on the home's Cellar card: the link with Copy and Open
- [ ] #2 With no address, "Set the shared link to show your published wines." linking Shared link, or "No shared link yet." for someone who can't set it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `pages/wines.md` (the line under the title, `SharedLinkLine`), `pages/home.md` (Cellar's card) and `patterns/features.md`; designs `#wines`, `#wines-no-address`, `#home-cellar`.

- `ui/`: a new inline part for the line, as the designs draw it: the address without its scheme, muted, then Copy and Open as small ghost icon buttons named by their labels, Copy's label becoming "Copied" with a check for 2 seconds (`useCopied`, as `LinkRow` and `CopyableId`), Open a new tab. And an underlined same-tab text link for "Set the shared link…", the app's `Link` through `asChild`.
- `PageHeader`: its line under the title takes a part, not only text, so Wines can put the line there (Details, Languages and Shared link keep passing text). `PageHeaderSkeleton` already has the line's bar (`hasDescription`).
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
<!-- SECTION:NOTES:END -->
