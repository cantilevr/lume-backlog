---
id: LUME-248
title: 'Catalogue: the filters'
status: To Do
assignee: []
created_date: '2026-12-15T00:45:15Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-247
type: feature
project: lume-cellar
ordinal: 206000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 7 of Cellar: Shared catalogue, Filter and scroll.

Built from lume-cellar `pages/catalogue.md` (the filters). Designs: `#catalogue`, `#catalogue-no-match`.

Docs to update: doc-4, "Where it's used": lume-cellar's row.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Producer, region and grape are selects of the seller's values, "All" first; Apply works without JavaScript, and they apply at once with it
- [ ] #2 A filter matching nothing shows "No wines match these filters." with "Clear filters"
- [ ] #3 An end-to-end test applies a filter, with and without JavaScript
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
