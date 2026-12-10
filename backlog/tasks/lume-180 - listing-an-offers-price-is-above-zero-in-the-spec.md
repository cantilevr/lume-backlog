---
id: LUME-180
title: 'listing: an offer''s price is above zero in the spec'
status: To Do
assignee: []
created_date: '2026-12-10T22:28:54Z'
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
