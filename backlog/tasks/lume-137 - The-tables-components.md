---
id: LUME-137
title: The table's components
status: Done
assignee: []
created_date: '2026-12-08T15:25:37Z'
updated_date: '2026-12-10T19:40:00Z'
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
- [x] #1 `DataTable` shows its rows, its skeleton while loading, and a row as a link when given one.
- [x] #2 `ToggleGroup` marks one choice and reports a change. `Thumbnail` fits an image in its square, or shows its icon.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/patterns/features.md` (Cellar's `ui/` pieces), `docs/patterns/testing.md`, `docs/patterns/accessibility.md`, `docs/pages/wines.md`, and the Wines design (`lume-designs`, `src/console/cellar/Wines.tsx`; [`#wines`](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#wines)). No page uses them yet: LUME-138 builds `WineTable`, `WineThumbnail` and `WineFilters` on them.

```mermaid
flowchart TB
  subgraph ui["src/ui/"]
    table["table.tsx: shadcn's Table, as copied"]
    dt["data-table.tsx: DataTable&lt;Row&gt;, DataTableSkeleton"]
    tg["toggle-group.tsx, toggle.tsx: shadcn's, one choice always marked, --control-height"]
    th["thumbnail.tsx: Thumbnail"]
    dt --> table
  end
  wt["WineTable (LUME-138)"] --> dt
  wth["WineThumbnail (LUME-138)"] --> th
  wf["WineFilters (LUME-138)"] --> tg
```

- **`DataTable<Row>`**: `columns` (`key`, `header`, `cell(row)`, `align?`, `isPlaceholder?(row)`), `rows`, `rowKey`, an optional `media(row)`, and an optional `rowLink(row)`, the app's `Link`. shadcn's `Table` in a bordered box, numbers tabular. No TanStack Table: the API gives the order and the pages, and nothing sorts, filters or selects on screen (agreed).
- **A row as a link**: `rowLink(row)` is cloned around the first column's cell, as `Choice` does, and its `::after` covers the row (`tr` relative): a click anywhere opens it, a modified click opens a new tab, one Tab stop per row, the link named by its cell (agreed).
- **The media column**: `media(row)`, first and narrow, its header an empty `<td>`, as the design draws it, since `axe` flags an empty `<th>` (agreed).
- **`DataTableSkeleton`**: `columns`, `rows` (5), `hasMedia`: the bordered box, a header of bars and rows of bars, the first a 40px square with `hasMedia`, so a row loading is as tall as one loaded (agreed).
- **`ToggleGroup`**: shadcn's, single choice only, with a required `value` and `label`; pressing the marked choice changes nothing, so `onValueChange` only gets a choice, never `""`. Items take their height from `--control-height`; outline, spaced, as the design (agreed).
- **`Thumbnail`**: `src`, `icon`, `size` `"lg"` (40px) or `"xl"` (64px), as `LogoAvatar` names them; the image fitted whole, `alt=""`, on a muted square; the icon when there's no image or it fails to load (agreed).
- On a narrow screen the table scrolls sideways in its box, shadcn's own; no card layout (agreed).
- **Tests**, in `test/ui/`, browser mode: `data-table.test.tsx`, `toggle-group.test.tsx`, `toggle.test.tsx`, `thumbnail.test.tsx`.
- **Docs**: `features.md`'s Cellar table rows for these four.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The link goes on the first column, rather than on a column marked `isLink`, and the media column is its own prop, `media(row)`, rather than a column marked `isMedia`: neither can then be set twice or forgotten, and every column has a header.
- `toggle.tsx` comes with `toggle-group.tsx` from shadcn's CLI (its `toggleVariants`); `Toggle` also takes its height from `--control-height`, and has its own height test, though nothing uses it yet.
- `ToggleGroup` is Radix's single toggle group: a `radiogroup` of `radio`s, named by `label`. Its value is controlled, so pressing the marked choice, which Radix reports as `""`, is dropped and the marked one stays.
- The stretched link relies on `position: relative` on a `tr`. The ui tests run in Chromium; a throwaway run of `data-table.test.tsx` in WebKit passed too. A throwaway `axe` run over a `DataTable` with media and links, a `ToggleGroup` and a `Thumbnail` found no violations: the empty `<td>` header passes.
- `Column` is exported as a type, for `WineTable`'s columns.
- Agreed after the review: the first column is drawn in medium weight, and a column's `isPlaceholder(row)` draws its cell muted at normal weight, as `DescriptionItem` does, so `WineTable` can draw the design's name and "No name" without `className`.
- From a fresh review: the row-link test clicks every row's price, so it fails if a row isn't `relative` (each link's `::after` would then cover the whole table, the last on top); the skeleton's header cells are `<td>`s, since `axe` flags `<th>`s holding only bars; its bars are 20px, text's line, so a skeleton row is as tall as a loaded one without media too; the box clips its rounded corners (`overflow-hidden`), as shadcn's own data table does; `align: "end"` is `text-end`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/31
<!-- SECTION:FINAL_SUMMARY:END -->
