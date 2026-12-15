---
id: LUME-249
title: 'Catalogue: more wines as the buyer scrolls'
status: To Do
assignee: []
created_date: '2026-12-15T00:45:18Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-248
type: feature
project: lume-cellar
ordinal: 207000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 7 of Cellar: Shared catalogue, Filter and scroll.

Built from lume-cellar `pages/catalogue.md` (more wines), `patterns/search.md` (`?after=`). Designs: `#catalogue-loading-more`, `#catalogue-load-more-failed`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The next 24 wines load near the grid's end, one call at a time; a spinner shows after 300 ms; a failure says so, with "Try again"
- [ ] #2 Without JavaScript, "More wines" opens the `?after=` address, noindex, follow; a refused cursor redirects to the first page with the filters
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
