---
id: LUME-157
title: 'cellar: filter the wines'
status: Done
assignee: []
created_date: '2026-12-08T15:26:27Z'
updated_date: '2026-12-12T11:09:00Z'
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
- [x] #1 `?producer=`, `?region=` and `?grape=` match a whole value, ignoring case and accents (the `pt_primary` collation), and combine with `?status=`.
- [x] #2 A cursor made with other filters is refused with `paging.cursor.invalid`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/cellar/use-cases/list-wines.md` (filters) and `patterns/paging.md`.

- `WineQuery` gains `producer`, `region` and `grape` (`String?`), as `application.md` draws it. `ids` is left for the seller's list.
- `WineController.listWines` reads `?status=`, `?producer=`, `?region=` and `?grape=` through `WineFiltersRequest`, a `@ParameterObject`. Each value is trimmed, as stored values are, and a blank one is treated as left out (agreed with the user).
- `JooqWineRepository.conditionOf` adds `producer collate cellar.pt_primary = ?` and `region collate cellar.pt_primary = ?`, and for the grape `exists (select from wine_grape where … grape collate cellar.pt_primary = ?)`. Each is ANDed with `status`. `count` uses the same condition.
- `filtersOf` puts each filter, as sent, into the cursor, so a cursor from other filters is refused with `paging.cursor.invalid` by `Cursor.decode`. "Douro" and "douro" are different filters to the cursor, while "Douro " and "Douro" are the same once trimmed (agreed with the user).
- No index: an account has hundreds of wines at most (`persistence.md`), and the list's index already starts with `account_id`.
- Tests: `ListWinesTest` covers each filter matching a whole value with case and accents ignored and not a prefix, the filters combining with `status` and the total, and a cursor from other filters being refused. `ListWinesWebTest` covers the query parameters and a blank value. `WineRepositoryTest` is only added to if the grape's `exists` needs it.
- Docs: `list-wines.md` states that a blank value is left out. `persistence.md` and `web.md` already describe the filters.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Adding three `@RequestParam`s took `listWines` to 8 parameters, over detekt's `LongParameterList` (5 for a function). As agreed, the filters are bound into `WineFiltersRequest` with springdoc's `@ParameterObject`. The spec still lists each one as its own query parameter, so `openapi.json` only gains `producer`, `region` and `grape` and the generated clients keep their shape.
- Spring reports a wrongly typed value in a bound object (`?status=draft`) as `MethodArgumentNotValidException`, which fell through to a 500. `ProblemHandler` now answers it with 400 `request.malformed` and each field as `request.field.malformed`, which `errors.md` already promised for a query value of the wrong type. A fixture endpoint and a test cover it.
- From review: a padded filter (`?region=Douro%20`) matched nothing, because stored values are trimmed and `pt_primary` doesn't ignore spaces. The user chose to trim the filters.
- The grape filter is an `exists` over `wine_grape` in `cellar.pt_primary`. No new index: an account has hundreds of wines at most (`persistence.md`).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/83
<!-- SECTION:FINAL_SUMMARY:END -->
