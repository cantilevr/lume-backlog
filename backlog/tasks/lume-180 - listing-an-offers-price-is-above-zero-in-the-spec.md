---
id: LUME-180
title: 'listing: an offer''s price is above zero in the spec'
status: In Progress
assignee: []
created_date: '2026-12-10T22:28:54Z'
updated_date: '2026-12-10T22:30:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-134
type: feature
project: lume-api
ordinal: 116500
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `modules/platform/web/openapi.md`. An offer's price gets its own value schema, `listing.offer.price`, in `ListingValueSchemas`: `money`'s shape with `cents` at a minimum of 1, whose `x-codes` maps `too_small` to `listing.offer.price_invalid`. `NewOfferRequest.price` refers to it, as `ChangeWine`'s offers will; `money` stays general, with no minimum. The clients' `fieldsOf` and `codeOf` then give that code for an offer's price before sending, as LUME-134 did for units and volume, so Console writes no rule of its own for it (LUME-142).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 In the API client, an `AddWineBody` offer priced at 0 cents, or below, gives `listing.offer.price_invalid` before sending.
- [ ] #2 `money` elsewhere in the spec keeps no minimum.
- [ ] #3 The API still refuses a price of 0 with `listing.offer.price_invalid` on `offers[i].price`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `modules/platform/web/openapi.md` (value schemas, `x-codes`, the clients' `fieldsOf` and `codeOf`) and `modules/listing/application.md` (listing's spec schemas).

Today an offer's price is a `$ref` to `money`, whose `cents` has no minimum, and the clients' `fieldsOf.AddWineBody` has no entry under `offers[].price`, so a price of 0 passes `AddWineBody` and only the API refuses it, with `listing.offer.price_invalid` on `offers[i].price`.

- **The schema**, `ListingValueSchemas.offerPriceSchema()`: a `Fields` value schema, `listing.offer.price`, `money`'s shape: `cents` an `integer`, `minimum: 1`, `x-codes` `too_small`: `listing.offer.price_invalid`; `currency` `enum: [EUR]`. Built with a helper beside `moneySchema()` in `platform/web`'s `ValueSchemas`, so both moneys are written the same way and `money` keeps no minimum.
- **The request**, `NewOfferRequest.price`: `@field:Schema(ref = "#/components/schemas/listing.offer.price")`. `OfferResponse.price` stays `money`. `openapi.json` regenerated.
- **The clients**, `clients/scripts/extras.ts`: `valueTypesIn` follows a `$ref` to an object value schema into its fields, naming each field's value type `<schema>.<field>` (as the Kotlin side names them, `money.cents`), and `codesOf` takes a field's own `x-codes` under that name. So `fieldsOf.AddWineBody["offers[].price.cents"]` is `listing.offer.price.cents`, and `codesOf["listing.offer.price.cents"].too_small` is `listing.offer.price_invalid`; `codeOf` then gives it for 0 cents, by LUME-134's number rule.
- **Tests**: `ValueCodesTest` checks the price schema's minimum and code against `Offer.of`, and that `money` has no minimum; `clients/test/clients.test.ts` the new `fieldsOf` and `codesOf` entries; `clients/test/mutator.test.ts` an `AddWineBody` offer at 0 and at -1 cents gives `listing.offer.price_invalid`. `AddWineWebTest` already checks the API's refusal on `offers[i].price`.
- **Docs**: `openapi.md` (the value-type table, and `fieldsOf` on a `Fields` schema's fields) and `listing/application.md` (listing's spec schemas).
<!-- SECTION:PLAN:END -->
