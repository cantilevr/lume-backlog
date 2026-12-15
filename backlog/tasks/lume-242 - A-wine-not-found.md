---
id: LUME-242
title: 'A wine: not found'
status: To Do
assignee: []
created_date: '2026-12-15T00:44:59Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-241
type: feature
project: lume-cellar
ordinal: 200000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4 of Cellar: Shared catalogue, A wine's page.

Built from lume-cellar `pages/wine.md` (gone), `pages/not-found.md`. Designs: `#shop-wine-gone`.

This task closes the slice. Check, in production: a wine opens from the catalogue, and an unpublished one answers 404.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A wine no longer published answers 404 "This wine is no longer in the catalogue." under the seller's header, with "See the catalogue" and noindex
- [ ] #2 A wineId that isn't a UUID answers 404 without calling the API
- [ ] #3 An end-to-end test opens a wine from the catalogue, and an unpublished one answers 404
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
