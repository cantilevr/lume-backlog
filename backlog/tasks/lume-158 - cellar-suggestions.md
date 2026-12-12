---
id: LUME-158
title: 'cellar: suggestions'
status: In Progress
assignee: []
created_date: '2026-12-08T15:26:30Z'
updated_date: '2026-12-12T13:19:00Z'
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
- [ ] #1 `GET .../cellar/suggestions?field=producer&prefix=quin` answers the account's producers starting with it, ignoring case and accents, at most 10. Regions and grapes work the same way.
- [ ] #2 It needs `cellar:wines:list`. An unknown `?field=` is 400 `request.field.malformed`.
- [ ] #3 A blank prefix, or one over 120 characters, answers nothing, and `%`, `_` and `\` match as themselves.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/cellar/use-cases/suggest.md`, with the layer files it touches.

- **`SuggestionField`** (`core/application/port/`): `PRODUCER`, `REGION`, `GRAPE`, each with a lowercase `key` and `of(raw)`, as `Language` does.
- **Web:** `SuggestionFieldConverter`, a `Converter<String, SuggestionField>` bean that calls `of`. An unknown value fails Spring's binding, and the existing handler answers 400 `request.malformed` with field `field`. A missing `field` or `prefix` is a missing parameter, so it gets the same 400. `WineController` gets `GET /accounts/{accountId}/cellar/suggestions`. Its `field` lists the three keys in the spec, and it answers `SuggestionsResponse { values }`.
- **`Suggest`** query use case: `Suggest.Query(account, field, prefix) : Query<List<String>>, ForAccount`, permission `cellar:wines:list`. It trims the prefix. A blank prefix, or one over 120 characters, answers no values without reading. Otherwise it calls `WineReader.suggest`.
- **`WineReader.suggest(@InAccount account, field, prefix)`**, read-only, calls `WineRepository.suggest(field, prefix)`.
- **`JooqWineRepository.suggest`**: it escapes `\`, `%` and `_`, then matches `like 'prefix%' collate cellar.pt_primary` on `wine.producer`, `wine.region` or `wine_grape.grape`. It returns distinct values the collation holds equal, one spelling each: the spelling of the most recently created wine. They come in `pt_primary` order, at most 10. Row-level security keeps it to the account's wines.
- **Tests:**
  - The repository's own test: prefix, case and accents, one spelling, order, limit 10, the escaped `%` `_` `\`, and drafts and published both counting.
  - `SuggestTest`: each field, a blank prefix, one over 120 characters, a trimmed prefix, and another account's values left out.
  - `SuggestWebTest`: 200 with the values, 403 without `cellar:wines:list`, 400 for an unknown or missing `field` and a missing `prefix`.
  - The OpenAPI spec is regenerated.
- **Docs:** `suggest.md`, `web.md` and `application.md`, for the trimmed prefix, `SuggestionField` and the converter. `persistence.md` if the query differs from what it says.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: `field` is an enum with a lowercase key, bound through a Spring `Converter` so that Spring's binding failure gives the 400. `platform`'s `Malformed` has no field errors.
- Agreed: the prefix is trimmed before the blank check, the length check and the match.
<!-- SECTION:NOTES:END -->
