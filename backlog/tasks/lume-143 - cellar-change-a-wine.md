---
id: LUME-143
title: 'cellar: change a wine'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:52Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-134
type: feature
project: lume-api
ordinal: 118000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

Built from `use-cases/change-wine.md` and the change-wine flow in `application.md`. Builds `ChangeWine`, `ChangeWineRequest`, `WineStore.change`, `WineRepository`'s `lock` and `update`, `WineController`'s `PUT` and `WineChanged`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `PUT .../cellar/wines/{wineId}` replaces the facts, name, notes and offers, and answers the new version. A version that isn't the wine's is refused with `conflict.stale`.
- [ ] #2 A `PUT` that changes nothing writes nothing and publishes nothing. A change that would leave a published wine incomplete is refused with 422 `cellar.wine.incomplete` and `missing`, and nothing is saved. An unknown wine is 404 `cellar.wine.not_found`.
- [ ] #3 Offers kept by id keep their id. A published wine stays published, still holding what publishing needs.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
