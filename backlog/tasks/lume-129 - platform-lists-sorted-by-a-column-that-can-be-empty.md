---
id: LUME-129
title: 'platform: lists sorted by a column that can be empty'
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:18Z'
updated_date: '2026-12-09T19:58:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `modules/platform/web/paging.md`.

**Cursor**
- `Cursor.encode` takes `List<String?>`, and `Position.sortValues` is `List<String?>`: a sort value may be `null`, and decoding gives it back as `null`.

**Keyset** (new, `platform.persistence`)
- `Keyset(columns, id)`: a list's order as its sort columns and its id.
- `order`: each column `nulls last`, then the id.
- `after(position)`: the keyset condition, spelled out column by column, since a row comparison can't hold a `null`. For column *i*, the earlier columns equal the cursor's values (`is not distinct from`, so `null` matches `null`), and column *i* is after its value: `c > v or c is null` when the value is set, nothing when it's `null` (empty values are last). The last step is the id, `id > id0`. `null` position is no condition (the first page). Cursor values are strings, converted to each column's type by jOOQ.
- `JooqAccountRepository.page` uses it too, in place of its row comparison, so every list writes its keyset condition one way.

**Tests**
- `CursorTest`: a `null` sort value reads back as `null`.
- `KeysetTest`, against the test database: the test module's `widget` gains two nullable columns (a text and an int) in a `V3` migration; paging the widgets by them, two at a time, puts empty values last and returns every widget once.
- `AccountRepositoryTest`'s paging tests keep passing.

**Docs**: `platform/web/paging.md`'s last bullet and diagram name `Keyset`; `platform/persistence/persistence.md` and `platform/testing/testing.md` follow; the platform README's table names `Keyset`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: one shared `Keyset` in `platform.persistence` instead of each repository spelling out its condition (the doc said the repository would); the test runs over nullable columns added to the test module's `widget`; the accounts list moves to `Keyset` too.
<!-- SECTION:NOTES:END -->
