---
id: LUME-187
title: 'cellar: a wine''s grapes and formats have their maxima in the spec'
status: Done
assignee: []
created_date: '2026-12-10T21:21:58Z'
updated_date: '2026-12-11T15:05:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-144
type: feature
project: lume-api
ordinal: 119300
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

The domain refuses an 11th grape (`cellar.grapes.too_many`, `{max: 10}`) and a 21st offer (`listing.offers.too_many`, `{max: 20}`), but the spec says neither: `grapes` and `offers` have no `maxItems` in the add and change requests. So the client has no constant for either, and Console's wine form writes 10 and 20 itself, against `forms.md`'s rule that every rule comes from the spec. Found during LUME-140, where the user agreed `TagsField` takes `max` from the page until the spec holds it.

"No grape twice, case and accents ignored" can't be said in the spec (`uniqueItems` is exact), so it stays a prop of `TagsField`. A new `maxItems` on a request field is a breaking change: the merge makes lume-api, and the api client, a new major.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 In the API client, an `AddWineBody` or `ChangeWineBody` with 11 grapes gives `cellar.grapes.too_many` before sending, and one with 21 offers gives `listing.offers.too_many`.
- [x] #2 The API client exports both maxima as constants.
- [x] #3 The API still refuses an 11th grape and a 21st offer with those codes.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- **A new rule, `too_many`**: `maxItems` of a list gives `<schema>.too_many`. It goes in `ValueRules`, in `openapi.md`'s codes table and in the mutator's `codeOf`, where Zod's `too_big` on an array becomes `too_many`, not `too_long`.
- **Grapes**: a value schema, `cellar.grapes`, in `CellarValueSchemas`: a `ListOf` `cellar.grape`, `maxItems: Grapes.MAX` (10). `ListOf`'s `minItems` and `unique` become optional, since grapes have neither (the accent-blind duplicate rule stays the API's and `TagsField`'s). `AddWineRequest.grapes` and `ChangeWineRequest.grapes` refer to it. `extras.ts`'s `fieldsOf` follows a ref to a list into its items, so it gives `grapes` → `cellar.grapes` and keeps `grapes[]` → `cellar.grape`.
- **Offers**: their items differ between the add request (`NewOfferRequest`) and the change request (`OfferRequest`), so they get no schema of their own. Each request's `offers` field carries `maxItems: ListingRules.OFFERS_MAX` (20) and `x-value-type: listing.offers`, and `fieldsOf` reads that label as the field's value type: `offers` → `listing.offers`, giving `listing.offers.too_many`. Agreed with the user.
- **Constants**: Orval's own, from `maxItems`: `schemas.addWineBodyGrapesMax`, `schemas.changeWineBodyGrapesMax`, `schemas.addWineBodyOffersMax`, `schemas.changeWineBodyOffersMax`. Agreed with the user.
- **Docs**: `openapi.md` (value types table, codes table, `x-value-type`, list refs, `fieldsOf`, constants) and cellar's `web.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- springdoc writes a `List` field with `@field:Schema(ref = ...)` as the `$ref` plus `type: array` and `items: {type: string}`, and Orval reads those siblings over the referenced schema: the grapes lost their items' `min(1).max(120)`. A new springdoc customiser, `ValueSchemas.writeListsAsRefs`, writes a list field that refers to a schema as the `$ref` alone. It also applies to the accounts' `languages` responses, which now validate as `enum ['pt', 'en']` in the client (they were `zod.string()`).
- `ListOf`'s items are written as a full `#/components/schemas/...` ref: swagger only expands short refs without a dot, so `cellar.grape` stayed a bare name.
- `docs/modules/cellar/web.md` still said an offer's `price` refers to `money`; since LUME-180 it refers to `listing.offer.price`. Corrected while rewriting that paragraph.
- The offers' value type is named once, `ListingRules.OFFERS` (`listing.offers`), which both requests write as `x-value-type`; `ValueCodesTest` checks its `too_many` code is `ListingCodes.OFFERS_TOO_MANY`, so a renamed code can't leave the client showing one the API never answers. Found in review.
- A new `maxItems` on a request field is a breaking change: the merge makes lume-api and the api client a new major (`breaking-change` label).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/77
<!-- SECTION:FINAL_SUMMARY:END -->
