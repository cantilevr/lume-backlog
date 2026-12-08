---
id: LUME-126
title: 'listing: create and read listings'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:11Z'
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
- [ ] #1 `create` makes a listing in the caller's transaction, and refuses a text in a language the account lacks with `listing.language.unused`, on its field.
- [ ] #2 `create` refuses the same inputs as the domain, with the same codes, each on its field (`offers[1].label.pt`).
- [ ] #3 `get` of another account's listing is `LISTING_NOT_FOUND`. `getAll` answers the listings in the order asked.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
