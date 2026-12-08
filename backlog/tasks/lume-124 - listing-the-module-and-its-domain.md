---
id: LUME-124
title: 'listing: the module and its domain'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:06Z'
updated_date: '2026-12-08T15:26:57Z'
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
