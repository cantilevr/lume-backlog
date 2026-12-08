---
id: LUME-130
title: 'cellar: the module and its wines'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:21Z'
updated_date: '2026-12-08T15:26:57Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-129
type: feature
project: lume-api
ordinal: 105000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from cellar `domain.md`, `persistence.md` and `application.md` (permissions, errors): - domain: all of `Wine` but the sheet, including `changeFacts`, `publish`, `unpublish` and `missing`, `WineFacts`, `Producer`, `Region`, `Grape`, `Vintage`, `Alcohol`, `WineStatus`, `WineListing`, `WineOffer`, `WineOffers`; - `CellarPermissions`, declaring only the `OWNER`'s role permissions: the `WINES_*` except `WINES_UNPUBLISH_UNNAMED`, `PHOTOS_*` and `SHEETS_*`, not `IMPORTS_*` (`FILES_SWEEP` comes in LUME-163); and `CellarErrors`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The values refuse what their docs refuse: a vintage before 1800, alcohol outside 0 to 250 tenths, over 10 grapes.
- [ ] #2 Two grapes that differ only in case or accents ("Touriga Nacional", "touriga nacional") are refused with `cellar.grapes.duplicate`.
- [ ] #3 Every cellar permission is the `OWNER`'s, and none is held outside an account.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
