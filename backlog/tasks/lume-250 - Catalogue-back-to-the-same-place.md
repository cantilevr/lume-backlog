---
id: LUME-250
title: 'Catalogue: back to the same place'
status: To Do
assignee: []
created_date: '2026-12-15T00:45:20Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-249
type: feature
project: lume-cellar
ordinal: 208000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 7 of Cellar: Shared catalogue, Filter and scroll.

Built from lume-cellar `pages/catalogue.md` (the place kept in sessionStorage).

This task closes the slice. Check, in production: with 25 or more published wines (typed in Console, or added through the API with a session, as the e2e seed does), the 25th loads on scrolling.

Docs to update: doc-4, "Where it's used": lume-cellar's row.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Back from a wine shows the wines loaded before, scrolled to where the buyer was
- [ ] #2 Any other arrival starts from the first 24
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
