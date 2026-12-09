---
id: LUME-126
title: 'listing: create and read listings'
status: Done
assignee: []
created_date: '2026-12-08T15:25:11Z'
updated_date: '2026-12-09T16:52:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-125
type: feature
project: lume-api
ordinal: 101000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from listing `application.md`. Builds: - `ListingApi`'s `create`, `get` and `getAll`, `ListingApiImpl`, `ListingStore` and `ListingReader`; - the front door's types: `ListingInput`, `OfferInput`, `ListingDetails`, `ListingChange` and `ListingOffer`; - the front door's copies of `TranslatedText` and `Quantity`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `create` makes a listing in the caller's transaction, and refuses a text in a language the account lacks with `listing.language.unused`, on its field.
- [x] #2 `create` refuses the same inputs as the domain, with the same codes, each on its field (`offers[1].label.pt`).
- [x] #3 `get` of another account's listing is `LISTING_NOT_FOUND`. `getAll` answers the listings in the order asked.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `ListingApi` with `create(account, NewListing, languages)`, `get(account, listing)` and `getAll(account, listings)`, and `ListingApiImpl` calling `ListingStore.create` and `ListingReader.get`/`getAll`. Every call joins the caller's transaction, held to its account by `@InAccount`.
- The front door's types: `NewListing` and `NewOffer` for `create`, neither with an id (`ListingInput` and `OfferInput`, with an offer's optional id, come with `change` in LUME-128); `ListingDetails` and `ListingOffer` for what it answers.
- The front door's copies of `TranslatedText` (its values only, no id: `of(values, max, tooLong)` and `languages`) and `Quantity` with `QuantityUnit`, with the domain's rules. A parameterised test checks each pair refuses and keeps the same values.
- `FrontDoorTypes`, beside `ListingApiImpl`, maps the front door's types to the domain's through `Fields`, giving each text and offer a new id from the clock: `Offer.of` refuses `units` and `price` on `offers[i].units` and `offers[i].price`. `ListingStore.create` then calls `Listing.create`, whose refusals (`listing.language.unused` on `offers[1].label.pt`, too many offers and duplicates on `offers`) come all together. A request with both kinds gets the value refusals first.
- A text too long is refused on its language's field, `name.pt`: `InvalidValue` gets an optional `at`, the part below the field, which `Fields.field` appends; both `TranslatedText` copies set it to the first language too long.
- `ListingDetails.photoUrl` is built from the stored key with `FileStore.publicUrl`.
- `get` refuses a listing not in the account with `NotFound(listing.not_found)`; `getAll` answers in the order asked, and an id with no listing fails loudly. `ListingErrors` gains `LISTING_NOT_FOUND`.
- `InCommand` moves from identity's test fixtures to platform's, for both modules' tests.
- Tests: `ListingApiTest`, and the copies' checks in `TranslatedTextTest` and `QuantityTest`.
- Docs: listing `application.md`, `domain.md`; cellar `add-wine.md`, `application.md`, `web.md` (the new input types, no `offers[i].id` refusal on add); `platform/error/errors.md` and `shared/values.md` (`at`); `patterns/testing.md` / platform `testing.md` (`InCommand`).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: the front door's `TranslatedText` holds values only; a text too long is on `name.<language>`; `create` has its own input types, without ids; refusals come in two stages; the photo's URL comes from `FileStore.publicUrl`; `InCommand` moves into platform's fixtures.
- `Offer.of` uses `at` too, `units` or `price`, so `Fields` puts its refusal on `offers[i].units` or `offers[i].price`, as add-wine's table says, with no mapping by code.
- Separate input types reach cellar's docs: `AddWineRequest`'s offers are a `NewOfferRequest`, with no `id`, so an id sent when adding is `request.field.unknown`, as a version is; add-wine's `offers[i].id: listing.offer.not_found` row goes. LUME-132's description names `OfferRequest`; it builds `NewOfferRequest` too, as `web.md` now says.
- The mapping lives in `FrontDoorTypes`, a component beside `ListingApiImpl`, so the impl stays three one-line calls. It's the one place that knows both the front door's types and the domain's, and the one with the clock for new ids.
- Reading maps the domain's values back through the front door's `of`, so a stored value that breaks today's rules fails loudly, as the repository's own read already does (LUME-125). `application.md` says so.
- A fresh review found no bugs. Applied: a `create` test for a text too long (`name.pt`, `offers[1].label.pt`), the domain doc naming who gives new ids, two misplaced sentences in `application.md`, `Offer.of`'s shape, `ListingFixtures` in `testing.md`, and tidier test assertions. Kept: `ListingApiTest` imports the same fixtures as `ListingRepositoryTest`, so the two share one Spring context.
- `getAll`'s loud failure names the ids missing: `account:… has no listing for [listing:…]`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/64
<!-- SECTION:FINAL_SUMMARY:END -->
