---
id: LUME-122
title: 'shared: money, languages, and listing ids'
status: Done
assignee: []
created_date: '2026-12-08T15:25:01Z'
updated_date: '2026-12-09T10:13:00Z'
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
- [x] #1 `Money` reads and writes `{"cents": 1250, "currency": "EUR"}`. Any other currency is refused where the JSON is read.
- [x] #2 `Languages.of` refuses an empty list with `languages.required`, and a language given twice with `languages.duplicate`. `DEFAULT` is Portuguese alone, and `main` is the first.
- [x] #3 The spec has the `money` and `languages` schemas, with their codes.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `modules/shared/values.md`, `patterns/money.md` and `modules/platform/web/openapi.md`:

- `shared`: `ListingId` and `OfferId` (UUIDv7, printed `listing:…`, `offer:…`); `Money` (data class, `of`, `euros`, refusing nothing) and `Currency` (`EUR`); `Languages`, a value class over the account's languages: `of` refuses none (or null) with `languages.required` and a language twice with `languages.duplicate`, `main` is the first, `DEFAULT` is Portuguese alone, `has(language)`. Codes in `SharedErrors`.
- JSON: `Money` is `{"cents", "currency"}` through Jackson's Kotlin module; another currency fails as an unknown enum value (400 `request.malformed`). `Languages` is written as its list of keys; a request reads a raw list and the controller builds it through `fields` (from LUME-123), like `Language`.
- `platform/web`: `ValueSchema` becomes a sealed type: `Text`, `Number`, `ListOf` (items refer to another schema), `Fields` (inline properties, all required); the writer is a `when` over it. New `languages` (array of `language`, `minItems: 1`, `maxItems: 2`, `uniqueItems`) and `money` (`cents` `integer` `int64`, `currency` `enum: [EUR]`) schemas, declared by `platform`.
- openapi.md's rule→code table gains `minItems: 1` → `<schema>.required` and `uniqueItems` → `<schema>.duplicate` (`ValueRules.DUPLICATE`), so the languages codes follow from its rules.
- Tests: `IdsTest` for the new ids, a Money JSON test against lume's mapper, a Languages test, `ValueCodesTest` for the languages codes, the committed `openapi.json`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: `ValueSchema` becomes a sealed type; the languages codes follow from two new rows in openapi.md's rule table (`minItems: 1` → `required`, `uniqueItems` → `duplicate`) rather than `x-codes`; a request reads languages as a raw list and the controller builds `Languages` through `fields`.
- `Languages` is a value class (Konsist: one `val`), so Jackson's Kotlin module writes it as its list, and each `Language` as its key: no new serializer.
- `Money`'s constructor is private (`@ConsistentCopyVisibility`); Jackson's Kotlin module still reads it, and an unknown currency fails as any unknown enum value (`InvalidFormatException`, which `ProblemHandler` answers 400 `request.malformed`).
- `maxItems` of `languages` is `Language.entries.size`: with each language once, a third can't be given.
- Fresh review: indented the rule table's new rows, added `Languages` to json.md's table, made the `maxItems` check assert the documented 2.
- The value schemas are written into both groups, so `openapi-admin.json` gains `languages` and `money` too, as it has `email` and `language`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/60
<!-- SECTION:FINAL_SUMMARY:END -->
