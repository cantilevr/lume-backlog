---
id: LUME-142
title: 'Add a wine: formats and prices'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:50Z'
updated_date: '2026-12-10T22:29:08Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-134
  - LUME-141
  - LUME-180
type: feature
project: lume-console
ordinal: 117000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/pages/add-wine.md` (`FormatsField`, `RepeatedRows`, shadcn's `Select` for the size). Designs: `#add-wine-refused-format`, `#add-wine-other-size`, `#add-wine-too-many-formats`.

This task closes the slice. Check, in production: in an account with Cellar on, add a wine with two formats, and see it in Wines and counted on the home.

Docs to update: doc-4, the seller's flow: add a wine: formats and prices.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An owner adds formats, a standard size, a case or another size in ml, each with a price and "IVA incluído", and removes them.
- [ ] #2 A refusal on `offers[2].price` lands on that row's price.
- [ ] #3 An end-to-end test adds a wine with two formats.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
