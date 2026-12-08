---
id: LUME-157
title: 'cellar: filter the wines'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:27Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-155
type: feature
project: lume-api
ordinal: 132000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Catalogue, Finding wines.

Built from `use-cases/list-wines.md` (filters).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `?producer=`, `?region=` and `?grape=` match a whole value, ignoring case and accents (the `pt_primary` collation), and combine with `?status=`.
- [ ] #2 A cursor made with other filters is refused with `paging.cursor.invalid`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
