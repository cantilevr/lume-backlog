---
id: LUME-125
title: 'listing: the tables and the repository'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:09Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-124
type: feature
project: lume-api
ordinal: 100000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from listing `persistence.md`. Builds: - the four tables, `listing.listing`, `listing.offer`, `listing.text` and `listing.translation`, with their policies and history triggers; - `ListingRepository` and `JooqListingRepository`.

The tables move here from the module's task, so each of the two is reviewable in one sitting.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A listing is stored with its name, description and offers, with every translation, and read back the same, in its account alone.
- [ ] #2 Each table is readable and writable only within its account.
- [ ] #3 Offers are stored by their ids, in the seller's order.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
