---
id: LUME-252
title: 'Search: canonical addresses'
status: To Do
assignee: []
created_date: '2026-12-15T00:45:26Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-250
type: feature
project: lume-cellar
ordinal: 210000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 8 of Cellar: Shared catalogue, Found and previewed.

Built from lume-cellar `patterns/search.md`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Each page's canonical address is its `?lang=` address, with `hreflang` alternates and `x-default` for a seller with two languages, and the plain address for one
- [ ] #2 A filter or a cursor is never part of the canonical address
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
