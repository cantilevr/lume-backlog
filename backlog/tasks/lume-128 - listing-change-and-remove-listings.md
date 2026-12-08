---
id: LUME-128
title: 'listing: change and remove listings'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:16Z'
updated_date: '2026-12-08T15:26:57Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-127
type: feature
project: lume-api
ordinal: 103000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from listing `application.md` and `domain.md`. Builds: - `ListingApi`'s `change` and `remove`; - `Listing`'s `rename`, `changeDescription` and `changeOffers`; - `TranslatedText.keeping`, and the offers' lasting ids; - `ListingRules`, `ListingCodes` and `ListingValueSchemas`, which use LUME-127's `minimum`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `change` keeps an offer sent with its id, its id unchanged; adds one sent without; drops the ones left out; and refuses an id the listing doesn't hold with `listing.offer.not_found` on `offers[i].id`.
- [ ] #2 `change` keeps translations in languages the account no longer has. `get` of a removed listing is `LISTING_NOT_FOUND`.
- [ ] #3 The spec has listing's value schemas, with their codes. Every number schema among them names its code in `x-codes`, so the client and the API give the same one.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
