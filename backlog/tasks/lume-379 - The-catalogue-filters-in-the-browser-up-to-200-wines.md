---
id: LUME-379
title: The catalogue filters in the browser, up to 200 wines
status: To Do
assignee: []
created_date: '2026-12-26T12:39:53Z'
labels:
  - lume-cellar
dependencies:
  - LUME-378
type: chore
ordinal: 300000
workflow_history:
  - at: '2026-12-26T12:39:53Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Each filter change waits for the server today. When a seller has up to 200 published wines, the API's largest page, the catalogue now comes with all of them and filters in the browser. Above 200, it stays as it is: the API filters, 24 at a time.

- `wineCount` (LUME-378) picks the path. If the answer still has a `next`, because a wine was published in between, the page falls back to the API's filters.
- The grid still draws 24 cards and adds 24 as the buyer scrolls, without a call.
- A filter's value matches as the API matches it, ignoring case and accents. An exact comparison got 4 of 96 options wrong on the test account.
- The filters stay in the address, each change a history entry.
- Wines published or unpublished while the page is open show after a reload, no longer at the next filter change.
- Known and out of scope: after reloading a wine's page, back lands up to about 300px from where the buyer was. `main` does the same. `pages/catalogue.md` promises the exact place in that case, so this task corrects that sentence.

Measured on a prototype with 200 wines, emulated slow 4G and a 4x slower CPU: a filter change went from 244 to 32 ms, and the first card from 1041 to 1059 ms.

Integration branch: chore/browser-filtering

Docs to update: lume-cellar's `pages/catalogue.md`, `patterns/rendering.md`, `patterns/layout.md` and `patterns/testing.md`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 With up to 200 wines, changing or clearing a filter shows the right wines without a request to the server
- [ ] #2 With more than 200 wines, the filters and scrolling work as they do today
- [ ] #3 A filter finds the same wines in the browser as in the API, whatever the case and accents
- [ ] #4 Back from a wine returns to the same filters, wines and scroll; back and forward move between filter changes; a shared link with filters opens filtered
- [ ] #5 The page first draws 24 cards, and scrolling reaches the last wine
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
