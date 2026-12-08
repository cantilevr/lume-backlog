---
id: LUME-122
title: 'shared: money, languages, and listing ids'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:01Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-120
type: feature
project: lume-api
ordinal: 97000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `modules/shared/values.md` and `patterns/money.md`. Builds `Money`, `Currency`, `Languages`, `ListingId` and `OfferId`. Platform's `ValueSchema` grows `array` and `object` schemas, for `languages` and `money` (`modules/platform/web/openapi.md`).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `Money` reads and writes `{"cents": 1250, "currency": "EUR"}`. Any other currency is refused where the JSON is read.
- [ ] #2 `Languages.of` refuses an empty list with `languages.required`, and a language given twice with `languages.duplicate`. `DEFAULT` is Portuguese alone, and `main` is the first.
- [ ] #3 The spec has the `money` and `languages` schemas, with their codes.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
