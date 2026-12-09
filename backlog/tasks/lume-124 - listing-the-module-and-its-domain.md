---
id: LUME-124
title: 'listing: the module and its domain'
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:06Z'
updated_date: '2026-12-09T13:38:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-123
type: feature
project: lume-api
ordinal: 99000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from listing `README.md` and `domain.md`. Builds: - `Module.LISTING`, a base module that always runs, with its package, since `ModulesTest` checks that every base module's entry has a module; - `Listing` as it's created, with its `Offer` and the offer's rules, `TranslatedText`, `Quantity`, `Unit` and `ListingErrors`.

Changing a listing (`rename`, `changeDescription`, `changeOffers`, `TranslatedText.keeping`) comes in LUME-128, with the offers' lasting ids.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `TranslatedText` trims each text and drops a blank one. `in(language, languages)` falls back only within the account's languages, never to a hidden one.
- [ ] #2 `Quantity` refuses zero or less with `listing.quantity.invalid`.
- [ ] #3 An offer refuses units under 1 (`listing.offer.units_invalid`) and a price of zero or less (`listing.offer.price_invalid`). A listing refuses two offers alike (`listing.offer.duplicate`), and over 20 (`listing.offers.too_many`, `max`).
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `Module.LISTING`, a base module, and the package `com.lumeserve.api.listing` with `internal/core/domain/`, so `ModulesTest`'s "every base module's entry has a module" passes.
- `TranslatedText`, a value class over `Map<Language, String>`: `of(values, max, tooLong)` trims each text, drops a blank one, answers none when none is left, and refuses one over `max` with `tooLong` and `max` (the caller puts it on the text's field). `in(language, languages)` answers that language if the account has it, else the account's languages in order, main first; never a hidden one. `languages` answers the languages it has.
- `Quantity.of(amount, unit)` refuses zero or less with `listing.quantity.invalid`; `QuantityUnit` is `ML` or `G` (renamed from `Unit`, which hides `kotlin.Unit` in the module's packages).
- `Offer.of(id, label, quantity, units, price)` refuses units under 1 with `listing.offer.units_invalid`, then a price of zero or less with `listing.offer.price_invalid`, one `InvalidValue` at a time.
- `Listing.create(id, account, name, description, offers, languages, now)`, version 0 and no photo. It collects its own refusals and throws them together as `Invalid` field errors: `listing.language.unused` on `name.en`, `description.en`, `offers[i].label.en`; `listing.offer.duplicate` on `offers` (same label, quantity and units; labels compared per language, case and accents ignored); `listing.offers.too_many` on `offers` with `max` 20.
- `ListingErrors` with the codes these use; the limits as constants (`NAME_MAX` 120, `DESCRIPTION_MAX` 2000, `LABEL_MAX` 80, `OFFERS_MAX` 20).
- Domain tests per type. Docs: `domain.md` and `application.md` say `QuantityUnit`, and `Invalid` (not `Refused`) for field errors.
- Changing a listing, `keeping` and the photo come in LUME-128 and LUME-152.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: `Listing.create` throws `Invalid` (application.md said `Refused`, which carries no fields); `Offer.of` refuses one fault at a time; a too-long text's error goes on the text's field; `Unit` is renamed `QuantityUnit`.
<!-- SECTION:NOTES:END -->
