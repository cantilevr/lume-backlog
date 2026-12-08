---
id: LUME-132
title: 'cellar: add a wine'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:25Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-131
type: feature
project: lume-api
ordinal: 107000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `use-cases/add-wine.md` and cellar `web.md`. Builds `AddWine`, `WineController`'s `POST`, `AddWineRequest`, `OfferRequest`, `WineResponse`, `OfferResponse`, `WineView`, `OfferView`, `WineStore`, with `add`, `WineAdded` and `CellarValueSchemas`. `WineAdded` has no `Subject` yet.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `POST /accounts/{accountId}/cellar/wines` makes a draft, its facts and listing in one transaction, and answers it. `sheetUrl` and the photo's URL are `null` until slices 4 and 5.
- [ ] #2 Each refusal in add-wine.md is answered on its field: `producer`, `offers[2].price` and the rest. The spec has the cellar value schemas, with their codes.
- [ ] #3 With Cellar off it's refused with `product.off`, and without `cellar:wines:add` with `access.denied`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
