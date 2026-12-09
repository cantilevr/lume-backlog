---
id: LUME-129
title: 'platform: lists sorted by a column that can be empty'
status: Done
assignee: []
created_date: '2026-12-08T15:25:18Z'
updated_date: '2026-12-09T21:38:00Z'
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
- [x] #1 A list sorted by a column with empty values puts them last, and paging through it returns every row once, across pages.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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
- `after` also bounds the first column, with `and`, so the query seeks the index: `is null` after an empty value, `>= value` when the column can't be empty.
- `JooqAccountRepository.page` uses it too, in place of its row comparison, so every list writes its keyset condition one way.

**Tests**
- `CursorTest`: a `null` sort value reads back as `null`.
- `KeysetTest`, against the test database: the test module's `widget` gains two nullable columns (a text and an int) in a `V3` migration; paging the widgets by them, two at a time, puts empty values last and returns every widget once.
- `AccountRepositoryTest`'s paging tests keep passing.

**Docs**: `platform/web/paging.md`'s last bullet and diagram name `Keyset`; `platform/testing/testing.md` and account `persistence.md` follow; the platform README's table names `Keyset`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: one shared `Keyset` in `platform.persistence` instead of each repository spelling out its condition (the doc said the repository would); the test runs over nullable columns added to the test module's `widget`; the accounts list moves to `Keyset` too.
- `Keyset` exposes `sortValues` (its column count), so a repository decodes its cursor with `keyset.sortValues` instead of a literal; `after` fails loudly if a position holds another number of values.
- `Keyset`'s id is a `Field<UUID?>`, since jOOQ's generated id columns are nullable in Kotlin.
- An empty value compares with `is null`, a set one with `=`: in a column's step the earlier columns are always one or the other, so no `is not distinct from` is needed.
- The test module's `widget` gains `colour` (text) and `size` (int) in `V3__add_widget_colour_and_size.sql`, with its jOOQ classes regenerated. `Widgets.addSorted` and `Widgets.sorted` write and page them.
- Checked by hand that `KeysetTest`'s paging test fails when a column's step drops `or column is null`.
- A fresh review found no correctness bug. It found that the column-by-column `or` can't seek the index, so moving the accounts list to `Keyset` made its later pages read every account before the cursor. Agreed with the user: `after` also bounds the first column, joined with `and`: `is null` when the cursor's first value is empty, `>= value` when the column can't be empty (read from jOOQ's `nullable()`, which a collated field keeps). A first column that can be empty, after a set value, gets no bound, since `>= v or is null` doesn't seek either; the wine list reads within its account then, hundreds of rows. `patterns/paging.md` names that exception.
- Checked by hand on Postgres 18, 200k accounts with `account_by_name` and the `pt_primary` collation, a cursor in the middle: with the bound, `Index Cond: name >= ...`, 12 buffers; without it, 144,449 rows removed by the filter.
- Also from the review: the paging loop in `KeysetTest` stops after one page more than there are rows, so a broken condition fails instead of looping; `Keyset` requires a column besides its id; doc wording on collations and the platform README's row order.
- Left, as forged cursors only: a cursor value that isn't a number, for a number column, converts to `null` (an odd page, not `paging.cursor.invalid`); `ListMyAccounts` given a forged `null` name answers 500, as it already did before this change. `Keyset` is ascending only; no list offers a descending order yet.
- lume-api docs changed here: platform `web/paging.md` (`Keyset` in the diagram and how `after` is built, replacing "the repository spells out"), platform `README.md` (a `persistence` row for `Keyset`), platform `testing/testing.md` (the widget's new columns and fixtures), account `persistence.md` (`page` goes through its `Keyset`), `patterns/paging.md` (the one list whose later pages aren't as fast as the first).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/67
<!-- SECTION:FINAL_SUMMARY:END -->
