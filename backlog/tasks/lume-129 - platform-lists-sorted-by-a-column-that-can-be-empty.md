---
id: LUME-129
title: 'platform: lists sorted by a column that can be empty'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:18Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-128
type: feature
project: lume-api
ordinal: 104000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `modules/platform/web/paging.md`. Cursors hold a `null` sort value, and the keyset condition is spelled out for one.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A list sorted by a column with empty values puts them last, and paging through it returns every row once, across pages.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
