---
id: LUME-159
title: 'Wines: the filters'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:32Z'
updated_date: '2026-12-08T15:26:58Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-156
  - LUME-158
type: feature
project: lume-console
ordinal: 134000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Catalogue, Finding wines.

Built from `docs/pages/wines.md` (`WineFilters`, `Combobox`). Design: `#wines-no-match`.

It bumps the client to the version with LUME-158.

Docs to update: doc-4, the seller's flow: wines: the filters.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Picking a producer, region or grape narrows the list, sending the exact value picked. Clearing it widens the list again.
- [ ] #2 Filters that match nothing show "No wines match", with a way to clear them.
- [ ] #3 An end-to-end test filters by a producer.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
