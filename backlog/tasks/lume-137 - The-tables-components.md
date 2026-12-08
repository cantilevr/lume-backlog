---
id: LUME-137
title: The table's components
status: To Do
assignee: []
created_date: '2026-12-08T15:25:37Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-136
  - LUME-134
type: feature
project: lume-console
ordinal: 112000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/patterns/features.md` (Cellar's `ui/` pieces). Builds `DataTable`, `DataTableSkeleton`, `ToggleGroup` and `Thumbnail`. No page uses them yet, so this task has component tests, not an end-to-end test.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `DataTable` shows its rows, its skeleton while loading, and a row as a link when given one.
- [ ] #2 `ToggleGroup` marks one choice and reports a change. `Thumbnail` fits an image in its square, or shows its icon.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
