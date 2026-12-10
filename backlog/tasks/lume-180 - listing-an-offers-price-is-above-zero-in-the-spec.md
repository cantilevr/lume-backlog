---
id: LUME-180
title: 'listing: an offer''s price is above zero in the spec'
status: Done
assignee: []
created_date: '2026-12-10T22:28:54Z'
updated_date: '2026-12-10T22:52:00Z'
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
- [x] #1 In the API client, an `AddWineBody` offer priced at 0 cents, or below, gives `listing.offer.price_invalid` before sending.
- [x] #2 `money` elsewhere in the spec keeps no minimum.
- [x] #3 The API still refuses a price of 0 with `listing.offer.price_invalid` on `offers[i].price`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `modules/platform/web/openapi.md` (value schemas, `x-codes`, the clients' `fieldsOf` and `codeOf`) and `modules/listing/application.md` (listing's spec schemas).

Today an offer's price is a `$ref` to `money`, whose `cents` has no minimum, and the clients' `fieldsOf.AddWineBody` has no entry under `offers[].price`, so a price of 0 passes `AddWineBody` and only the API refuses it, with `listing.offer.price_invalid` on `offers[i].price`.

- **The schema**, `ListingValueSchemas.offerPriceSchema()`: a `Fields` value schema, `listing.offer.price`, `money`'s shape, with `cents` at `minimum: 1` and `x-codes` `too_small`: `listing.offer.price_invalid`. Built by `ValueSchemas.moneyOf(name, minimumCents, codes)`, which `moneySchema()` uses too, so `money` keeps no minimum.
- **A `Fields` schema's fields are value types of their own**: each is written as its own schema, `<schema>.<field>` (`money.cents`, `listing.offer.price.cents`), which the object's property refers to by `$ref`. So the clients' `extras.ts` finds each field's value type and its `x-codes` as it does any value type's, unchanged: `fieldsOf.AddWineBody["offers[].price.cents"]` is `listing.offer.price.cents`, and `codesOf["listing.offer.price.cents"].too_small` is `listing.offer.price_invalid`.
- **The request**, `NewOfferRequest.price`: `@field:Schema(ref = "#/components/schemas/listing.offer.price")`. `OfferResponse.price` stays `money`. `openapi.json` and `openapi-admin.json` regenerated.
- **Tests**: `ValueCodesTest` checks the price's minimum and code against `Offer.of`, and that `money` has no minimum; `clients/test/clients.test.ts` the new `fieldsOf` entries; `clients/test/mutator.test.ts` an `AddWineBody` offer at 0 and at -1 cents gives `listing.offer.price_invalid`.
- **Docs**: `openapi.md` (a `Money` field, `Fields`, the value-type table, `fieldsOf`, where a money's refusal lands) and `listing/application.md` (listing's spec schemas).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed in chat: the minimum goes on a listing price type, not on `money`, so `money` stays general.
- Agreed in chat: a `Fields` schema's fields become schemas of their own, referred to by `$ref`, rather than written inline. Inline, `extras.ts` would have had to tell a value schema's object (`money`) from a request model (`NewOfferRequest`), both a `$ref` to an object, which only their names do. `money` gains `money.cents` and `money.currency` in the spec; its shape is the same.
- The `$ref` is written in full, `#/components/schemas/<name>`: swagger expands a bare name only when it has no dot, as `language` does for `languages`' items.
- The value schemas are written into both specs, so `openapi-admin.json` gains the new schemas too, as it holds `listing.offer.units` already; the admin client will publish with this merge.

- From a fresh review: once `cents` and `currency` had value types, `codeOf` gave a price without its cents `listing.offer.price.cents.required`, and another currency `listing.offer.price.currency.invalid`, codes the API never sends and Console has no sentence for; it gave `request.field.malformed` before. The API answers both with `request.field.malformed`, reading the JSON, so `moneyOf` names that code in `x-codes` for `required` on `cents`, and for `required` and `invalid` on `currency`, on `money` and every money built from it. Tested in the mutator and in `AddWineWebTest`, whose new malformed tests show the API names the same fields, `offers[0].price.cents` and `offers[0].price.currency`.
- A money's own rule is on its `cents`, so before sending the price's refusal is on `offers.0.price.cents`, and after on `offers[0].price`, the domain naming the money itself. `openapi.md` says so; Console's price field shows both (LUME-142).
- The `version` check counts the new minimum on a request field as one breaking change: the `breaking-change` label is on, as agreed, so this merge makes lume-api, and the api client, 3.0.0.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/73
<!-- SECTION:FINAL_SUMMARY:END -->
