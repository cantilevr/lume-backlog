---
id: LUME-144
title: 'cellar: remove a wine'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:55Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-143
type: feature
project: lume-api
ordinal: 119000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

Built from `use-cases/remove-wine.md`. Builds `RemoveWine`, `WineStore.remove`, `WineRepository.delete`, `WineController`'s `DELETE` and `WineRemoved`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `DELETE .../cellar/wines/{wineId}?version=` removes the wine and its listing in one transaction. It's then gone from the list and answers 404.
- [ ] #2 A stale version is refused with `conflict.stale`, and an unknown wine with 404 `cellar.wine.not_found`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
