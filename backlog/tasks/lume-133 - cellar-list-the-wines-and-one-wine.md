---
id: LUME-133
title: 'cellar: list the wines, and one wine'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:28Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-132
type: feature
project: lume-api
ordinal: 108000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `use-cases/list-wines.md` (status only; the other filters come in slice 6) and `get-wine.md`. Builds `ListWines`, `GetWine`, `WineQuery`, `WineReader`'s `page`, `WineRepository`'s `page` and `count` (`ListWines` calls `count`), and `WineController`'s `GET`s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `GET .../cellar/wines` answers the account's wines by producer, region and vintage, empty values last, paged, with `?status=`, and with `?count=true` answering `total`.
- [ ] #2 `GET .../cellar/wines/{wineId}` answers the wine, or 404 `cellar.wine.not_found`, another account's wine included. An unknown `?status=` is 400 `request.field.malformed`.
- [ ] #3 The name, the tasting notes and each format's label come back with every translation, those in a language the account doesn't have included.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
