---
id: LUME-135
title: Cellar's route and Product off
status: To Do
assignee: []
created_date: '2026-12-08T15:25:33Z'
updated_date: '2026-12-08T15:26:57Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-134
type: feature
project: lume-console
ordinal: 110000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/patterns/access.md` (`hasModule`, Product off), `docs/patterns/features.md` (`features/cellar`), `docs/patterns/routing.md` and `docs/patterns/shell.md`. Builds `hasModule`, the `/cellar` layout route, the Product off page, which isn't on `main` yet, and Cellar's sidebar entry.

It's the first Console task to bump the client, to the version with tasks LUME-122 to LUME-134. It adds a sentence for every code row of add-wine.md's and wines.md's Text tables, and wine.md's `cellar.wine.not_found` row, with the `listing` namespace in `features/cellar`, and `languages` in the test builders' `AccountResponse`. `account` imports no product.

Designs: `#product-off`, `#product-off-owner`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 With Cellar on and `cellar:wines:list`, Cellar is in the sidebar. With Cellar on but without `cellar:wines:list`, `/cellar/...` shows "No access", checked by a route test.
- [ ] #2 Every `/cellar/...` address shows "Product off" while Cellar is off, with the owner told how to turn it on.
- [ ] #3 An end-to-end test opens Cellar from the sidebar.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
