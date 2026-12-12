---
id: LUME-158
title: 'cellar: suggestions'
status: Done
assignee: []
created_date: '2026-12-08T15:26:30Z'
updated_date: '2026-12-12T16:44:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-157
type: feature
project: lume-api
ordinal: 133000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Catalogue, Finding wines.

Built from `use-cases/suggest.md`. Builds `Suggest`, `SuggestionsResponse` and `WineReader.suggest`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `GET .../cellar/suggestions?field=producer&prefix=quin` answers the account's producers starting with it, ignoring case and accents, at most 10. Regions and grapes work the same way.
- [x] #2 It needs `cellar:wines:list`. An unknown `?field=` is 400 `request.field.malformed`.
- [x] #3 A blank prefix, or one over 120 characters, answers nothing, and `%`, `_` and `\` match as themselves.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/cellar/use-cases/suggest.md`, with the layer files it touches.

- **`SuggestionField`** (`core/application/port/`): `PRODUCER`, `REGION`, `GRAPE`, each with a lowercase `key` and `of(key)`, as `Language` does.
- **Web:** `WineController` gets `GET /accounts/{accountId}/cellar/suggestions`.
  - Its `field` is a `SuggestionField`, bound by its key with `SuggestionFieldEditor`, which the controller registers in an `@InitBinder`. An unknown or missing value fails Spring's binding, and the existing handlers answer 400 `request.malformed` on `field`. A missing `prefix` gets the same 400 on `prefix`.
  - The spec lists the three keys, and the endpoint answers `SuggestionsResponse { values }`.
- **`Suggest`** query use case: `Suggest.Query(account, field, prefix) : Query<List<String>>, ForAccount`, permission `cellar:wines:list`. It trims the prefix. A blank prefix, or one over 120 characters, answers no values without reading. Otherwise it calls `WineReader.suggest`.
- **`WineReader.suggest(@InAccount account, field, prefix)`**, read-only, calls `WineRepository.suggest(field, prefix)`.
- **`JooqWineRepository.suggest`**: one query over `wine.producer`, `wine.region` or `wine_grape.grape` (joined to `wine`).
  - It matches the value collated in `cellar.pt_primary` with jOOQ's `startsWith`, which escapes `%`, `_` and the escape character.
  - `distinct on` that value, ordered by the value, then `created_at desc`, then `id desc`, limit 10. That keeps the newest wine's spelling and answers in `pt_primary` order.
  - Row-level security keeps it to the account's wines.
- **Tests:** `SuggestTest` covers the use case end to end, through the database. `SuggestWebTest` covers the endpoint. The OpenAPI spec is regenerated.
- **Docs:** `suggest.md`, `web.md` and `application.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: `field` is an enum with a lowercase key, bound by Spring, so that Spring's binding failure gives the 400. `platform`'s `Malformed` carries no field errors.
- Agreed: the prefix is trimmed before the blank check, the length check and the match.
- A `Converter<String, SuggestionField>` was the agreed binding, but it let `?field=PRODUCER` through. When a converter fails, Spring's `TypeConverterDelegate` falls back to `Enum.valueOf`. A `PropertyEditor` registered with `@InitBinder` has no fallback, so `SuggestionFieldEditor` binds instead. It is the same approach (Spring's binding fails, the existing handler answers), with a stricter mechanism. `web.md` says why.
- The like-escaping happens in the repository, through jOOQ's `startsWith`, since it is SQL's concern. The flow in `suggest.md` now says so: the old arrow read as if the reader escaped.
- The 10-value limit is a constant in `JooqWineRepository`, beside the query that applies it. The 120-character limit is `Suggest.PREFIX_MAX = Producer.MAX`, where the check is.
- `WineReader.suggest`'s `account` carries `@Suppress("UnusedParameter")`: only `@InAccount`'s aspect reads it, for row-level security, and Konsist requires it.
- Review: a fresh reviewer raised 7 findings, and all are settled and fixed in `a9b9822`.
  - The clock test is isolated.
  - The query is one `distinct on` with no outer select.
  - The matching uses `startsWith`.
  - The over-120 test now fails without the guard: 120 `ß` stored, 122 `s` asked.
  - `persistence.md` and `application.md` are fixed, and the prefix limit is tied to `Producer.MAX`.
- The reviewer noted that `persistence.md` already says the future public filters (`filters()`) use the same `distinct on` form. Whoever builds them keeps that true, or updates it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/84
<!-- SECTION:FINAL_SUMMARY:END -->
