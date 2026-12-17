---
id: LUME-266
title: 'cellar: its own model'
status: Done
assignee: []
created_date: '2026-12-17T16:37:33Z'
updated_date: '2026-12-17T19:01:00Z'
labels:
  - console
dependencies:
  - LUME-265
type: chore
project: lume-console
ordinal: 215000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/feature-models

The second of three (LUME-265 gives identity and account their `model/`, LUME-267 has lint enforce the boundaries). cellar's `api/` re-exports the client's types (`Wine`, `Offer`, `NewWine = AddWineRequest`, `WineChange = ChangeWineRequest`), which nine of its components and pages use; its upload fields (`photo-field`, `sheet-field`) and its filters and form (`useSuggestions`) call `api/`'s hooks directly, which they keep doing, on `model/` types.

Its reads (the wines, a wine, the counts, the filters, the suggestions, the title, the languages) and its changes (adding, changing, publishing, unpublishing and removing a wine, its photo and its sheet) share `Wine` and its mapping, so they move together.

Not part of Cellar: Shared catalogue.

Built from lume-console `docs/patterns/features.md` and `docs/patterns/testing.md` (a hook's test); lume-cellar `docs/patterns/layout.md`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 cellar's `api/` hooks take and return cellar's `model/` types, mapped from the client's answers, and so does what its `index.ts` gives the routes and account
- [x] #2 In cellar, the API client's types appear only in `api/`; components and pages take their types from `model/`
- [x] #3 Every page behaves as before: the page tests and the end-to-end tests pass unchanged, and each hook's test checks what it maps
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Following LUME-265's shape for `account` (`docs/patterns/features.md`, `model/`; lume-cellar's `docs/patterns/layout.md`):

- **`features/cellar/model/`**, cellar's own types, which import only other models and `platform/i18n`'s `Language`:
  - `wine.ts`: `Wine`, `Offer`, `Money`, `TranslatedText`, `WineStatus` (`"DRAFT" | "PUBLISHED"`), `WineFilterValues`, and what the form sends: `NewWine`/`NewOffer`, `WineChange`/`OfferChange`.
  - `upload.ts`: `PhotoUpload`, `SheetUpload` (their content types as unions) and `UploadTarget` (`url`, `key`).
  - `suggestion.ts`: `SuggestField` (`"producer" | "region" | "grape"`).
- **`api/`** maps the API's answers into the model, with the cache keeping the API's answer:
  - `wineOf` in `use-wine.ts`. `useWine` and `useWineTitle` map through `select`, `useWines` maps each page's items through `select`, and `useReloadWine` maps what it reads afresh. `Wine.status` is cast from the API's string to `WineStatus`, with no comment, since lume-api sends its enum's name (agreed).
  - Each change (`useAddWine`, `useChangeWine`, publish, unpublish, change and remove photo and sheet) still puts the raw answer in the cache, and gives `wineOf(answer)` to its caller and its `onChanged`.
  - The prepare-upload hooks take `PhotoUpload`/`SheetUpload` and give an `UploadTarget`.
  - `loadWines` gives nothing, as `loadAccount` does now. `index.ts` re-exports `WineFilterValues` from `model/`.
- Every component and page takes its types from `model/`. `photo-field`, `sheet-field`, `wine-filters` and `wine-form` keep calling `api/`'s hooks.
- **Tests:** the page tests and e2e stay unchanged. Each hook's test checks what it maps (the model it gives for the API's answer, with the cache keeping the answer), as `use-account.test.tsx` does. Component tests only change type imports where needed.
- **Docs:** `docs/patterns/features.md`'s `model/` paragraph names cellar's model and the status cast.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Branched from and into `cellar/shared-catalogue`, as asked, though the task's description names `chore/feature-models`. LUME-265 (#73) merged into `cellar/shared-catalogue` too.
- `wineOf` lives in `api/use-wine.ts`, and `use-wines.ts` imports it: the list and a wine share one mapping.
- `useWines` maps each page's items through `select`, so the cache keeps the API's pages, as `platform/`'s handling expects.
- `useWineTitle` and `wineTitleIn` map the cached wine with `wineOf` too. They still read the account's languages from the API's cached answer, in `api/`, which AC #2 allows.
- `WineCounts` stays in `api/use-wine-counts.ts`: it's the hook's own loading state, not an API type.
- The filters' helpers (`wineFiltersOf`, `hasFilters`, `wineStatusOf`, `filterTextOf`) stay in `api/use-wines.ts`. Only `WineFilterValues` moved to `model/`.
- The test builder's `aWine` now gives a `BuiltWine` (`WineResponse` with `status: WineStatus`). It's still an API answer for the page tests, and it fits the model for the component tests. `photo-field` and `sheet-field`'s tests take that type for their overrides. No page test changed.
- `loadWines` gives nothing now, as `loadAccount` does, so the routes get no API type from `index.ts`. Its two tests read the cache instead.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/74
<!-- SECTION:FINAL_SUMMARY:END -->
