---
id: LUME-130
title: 'cellar: the module and its wines'
status: Done
assignee: []
created_date: '2026-12-08T15:25:21Z'
updated_date: '2026-12-09T22:42:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-129
type: feature
project: lume-api
ordinal: 105000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from cellar `domain.md`, `persistence.md` and `application.md` (permissions, errors): - domain: all of `Wine` but the sheet, including `changeFacts`, `publish`, `unpublish` and `missing`, `WineFacts`, `Producer`, `Region`, `Grape`, `Vintage`, `Alcohol`, `WineStatus`, `WineListing`, `WineOffer`, `WineOffers`; - `CellarPermissions`, declaring only the `OWNER`'s role permissions: the `WINES_*` except `WINES_UNPUBLISH_UNNAMED`, `PHOTOS_*` and `SHEETS_*`, not `IMPORTS_*` (`FILES_SWEEP` comes in LUME-163); and `CellarErrors`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The values refuse what their docs refuse: a vintage before 1800, alcohol outside 0 to 250 tenths, over 10 grapes.
- [x] #2 Two grapes that differ only in case or accents ("Touriga Nacional", "touriga nacional") are refused with `cellar.grapes.duplicate`.
- [x] #3 Every cellar permission is the `OWNER`'s, and none is held outside an account.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- The package `com.lumeserve.api.cellar` with `internal/core/domain/` and `internal/core/application/permission/`. `Module.CELLAR` exists already.
- Values, each throwing `InvalidValue` for the use case's `Fields` to put on its field:
  - `Producer.of(raw)` and `Region.of(raw)`: trimmed, blank is none, over 120 is `cellar.producer.too_long` / `cellar.region.too_long` (`max` 120).
  - `Grape.of(raw)`: trimmed, blank is `cellar.grape.required`, over 120 is `cellar.grape.too_long`.
  - `Grapes.of(list)`, a value class like `Languages` (agreed): over 10 is `cellar.grapes.too_many` (`max` 10), then two alike when trimmed, lowercased and without accents is `cellar.grapes.duplicate`, one at a time.
  - `Vintage.of(raw, today: Year)`: 1800 to `today`, else `cellar.vintage.invalid` (`min` 1800, `max` the year).
  - `Alcohol.of(raw)`: 0 to 250 tenths, else `cellar.alcohol.invalid` (`min` 0, `max` 250).
- Folding text (NFD, marks removed, lowercased) moves to `shared` as `String.folded()` (agreed); `listing`'s `Offer` uses it too.
- `WineFacts`, `WineStatus` (`DRAFT`, `PUBLISHED`), `WineListing(named, offers)`, `WineOffer(quantity, units)` with `listing`'s `Quantity`, and `WineOffers.check(offers)`, which fails as a bug (not a refusal) on an offer without a quantity in ML.
- `Wine` without the sheet (LUME-155): `add(listing, account, facts, now)` a draft at version 0; `missing(listing)` in the order `producer`, `alcohol`, `name`, `offers`; `publish(listing)` refuses an incomplete wine with `Refused(cellar.wine.incomplete, missing)`, and answers false when already published (agreed); `unpublish()` answers false on a draft; `changeFacts(facts, listing)` refuses, before changing anything, a change that leaves a published wine incomplete, and answers whether the facts changed.
- `CellarPermissions` with the role permissions only: `WINES_ADD`, `CHANGE`, `REMOVE`, `PUBLISH`, `UNPUBLISH`, `LIST`, `VIEW`, `PHOTOS_*`, `SHEETS_*`; a bean in `CellarPermissionsConfig`. The rest come with their tasks.
- `CellarErrors` with only the codes this task refuses with (agreed), as LUME-124 did.
- Tests per type, and `CellarPermissionsTest`. Docs: cellar's `domain.md` shows `Grapes`; `shared`'s `values.md` the folding.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: `Grapes` value class; folding moves to `shared`; `publish` on a published wine answers false; `CellarErrors` holds only the codes used.
- `Wine` holds its facts as one `WineFacts`, not five fields, so its constructor mirrors what changes together and `changeFacts` compares them in one go. `domain.md`'s diagram shows it.
- `WineOffer` holds `listing`'s public `Quantity`, the one `ListingApi` answers and takes, so the store can map either way without a copy.
- `WineOffers.check` fails with `error(...)`, an `IllegalStateException`, on an offer without a quantity or with one in grams: a bug, never a refusal.
- `changeFacts` checks a published wine's completeness even when the facts didn't change, since the listing about to be saved may be what leaves it incomplete.
- The spec's `Permission` enum now lists cellar's 13, so `openapi.json` is regenerated. None is in `x-held-outside-accounts`.
- `Grape.of` takes `String?`, refusing none as blank, so a `null` in the grapes list is `cellar.grape.required` on its item.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/68
<!-- SECTION:FINAL_SUMMARY:END -->
