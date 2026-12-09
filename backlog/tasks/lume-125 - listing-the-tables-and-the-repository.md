---
id: LUME-125
title: 'listing: the tables and the repository'
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:09Z'
updated_date: '2026-12-09T14:17:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `listing`'s first migration, `V1__create_listing.sql`, with the four tables as `persistence.md` draws them: `listing.listing`, `listing.offer`, `listing.text` and `listing.translation`. Every key and foreign key includes `account_id`. `afterMigrate.sql` gives each table the standard policy and the history trigger. There is no foreign key to `account`.
  - `offer`: `(account_id, listing_id)` references the listing `on delete cascade`; `(account_id, listing_id, position)` is unique, `deferrable initially deferred`, and `position` counts from 0, the list index. Check constraints: the quantity's amount and unit are both set or both empty, the amount is above 0, the unit is `ML` or `G`, units are 1 or more, the price is above 0, and the currency is `char(3)` in (`EUR`).
  - `translation`: `(account_id, text_id)` references the text `on delete cascade`, `(account_id, text_id, language)` is unique, and the language is `pt` or `en`.
  - The listing's name and description and the offer's label reference `text` by `(account_id, ..._text_id)` with a plain foreign key, so deleting a text that something still uses fails loudly.
- `TextId` in `shared/Ids.kt`, like `ListingId` and `OfferId`. `TranslatedText` carries its id: `of(id, values, max, tooLong)`. The caller makes the id with its clock, as it does for a new offer, so the domain still has no clock. A text row's id is the `TranslatedText`'s.
- `ListingRepository` (`insert`, `find`, `findAll`) and `JooqListingRepository`. `insert` writes the texts and their translations, then the listing, then the offers in order. `find` and `findAll` take three queries whatever the count: the listings, their offers in `position` order, and the translations of every text they use. `findAll` answers in the order asked and skips a missing id, which `ListingReader` (LUME-126) turns into a loud failure. `update`, `delete`, `photoKeys` and `nameOnlyIn` come with the tasks that use them.
- Test fixtures: `ListingBuilder.aListing(account, name, description, offers)` goes through `Listing.create` and the repository, in a fixture command. `anOffer(...)` returns a domain `Offer`. `ListingRows` is for the policy tests. The photo argument comes with LUME-152.
- Tests: `ListingRepositoryTest` (a listing round-trips with every translation; offers come back in the seller's order; another account's listing isn't found; `findAll` answers in the order asked) and `ListingTablesTest` (for each table: rows aren't seen from another account, and a row for another account can't be inserted; the history is recorded).
- Docs: `persistence.md` (the choices above, and which repository functions exist now), `domain.md` (`TranslatedText`'s id) and `testing.md` (`anOffer` returns `Offer`, and there's no photo yet).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: the repository has only `insert`, `find` and `findAll` for now; the builder takes domain `Offer`s; a text's id is a domain `TextId`, consistent with the other ids; offer positions count from 0; the currency and the unit have check constraints; the text foreign keys are plain (no cascade); `findAll` skips missing ids.
<!-- SECTION:NOTES:END -->
