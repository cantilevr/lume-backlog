---
id: LUME-125
title: 'listing: the tables and the repository'
status: Done
assignee: []
created_date: '2026-12-08T15:25:09Z'
updated_date: '2026-12-09T15:08:00Z'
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
- [x] #1 A listing is stored with its name, description and offers, with every translation, and read back the same, in its account alone.
- [x] #2 Each table is readable and writable only within its account.
- [x] #3 Offers are stored by their ids, in the seller's order.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `listing`'s first migration, `V1__create_listing.sql`, with the four tables as `persistence.md` draws them: `listing.listing`, `listing.offer`, `listing.text` and `listing.translation`. Every key and foreign key includes `account_id`. `afterMigrate.sql` gives each table the standard policy and the history trigger. There is no foreign key to `account`.
  - `offer`: `(account_id, listing_id)` references the listing `on delete cascade`; `(account_id, listing_id, position)` is unique, `deferrable initially deferred`, and `position` counts from 0, the list index. Check constraints: the quantity's amount and unit are both set or both empty, the amount is above 0, the unit is `ML` or `G`, units are 1 or more, the price is above 0, and the currency is `char(3)` in (`EUR`).
  - `translation`: `(account_id, text_id)` references the text `on delete cascade`, `(account_id, text_id, language)` is unique, and the language is `pt` or `en`.
  - The listing's name and description and the offer's label reference `text` by `(account_id, ..._text_id)` with a plain foreign key, so deleting a text that something still uses fails loudly.
- `TextId` in `shared/Ids.kt`, like `ListingId` and `OfferId`. `TranslatedText` carries its id: `of(id, values, max, tooLong)`. The caller makes the id with its clock, as it does for a new offer, so the domain still has no clock. A text row's id is the `TranslatedText`'s.
- `ListingRepository` (`insert`, `find(account, id)`, `findAll(account, ids)`) and `JooqListingRepository`. `insert` writes the texts and their translations, then the listing, then the offers in order. `find` and `findAll` take three queries whatever the count: the listings, their offers in `position` order, and the translations of every text they use. `findAll` answers in the order asked and skips a missing id, which `ListingReader` (LUME-126) turns into a loud failure. `update`, `delete`, `photoKeys` and `nameOnlyIn` come with the tasks that use them.
- Test fixtures: `ListingBuilder.aListing(account, name, description, offers, languages)` goes through `Listing.create` and the repository, in a fixture command. `anOffer(...)` and `aText(...)` return the domain's `Offer` and `TranslatedText`. `ListingRows` is for the policy tests. The photo argument comes with LUME-152.
- Tests: `ListingRepositoryTest` and `ListingTablesTest`.
- Docs: `persistence.md` (the choices above, and which repository functions exist now), `domain.md` (`TranslatedText`'s id), the module's `testing.md` (the builder as built), and `patterns/testing.md` (the test heap).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: the repository has only `insert`, `find` and `findAll` for now; the builder takes domain `Offer`s; a text's id is a domain `TextId`, consistent with the other ids; offer positions count from 0; the currency and the unit have check constraints; the text foreign keys are plain (no cascade); `findAll` skips missing ids.
- `TranslatedText` changes from a value class to a data class, since it now holds its id with its values. Two texts are equal only if their ids are too. `Offer.isLike` already compares labels by their values, so it's unaffected. LUME-128's "did the name change" must compare values, not the texts as a whole.
- Translations take their ids from `uuidv7()`, as `account_language` does: nothing outside the table points at one, and the domain has no translation entity.
- The three text foreign keys each have an index, `(account_id, ..._text_id)`. Without one, deleting a text (LUME-128's `update` and `delete`) has to scan the whole table to check nothing still uses it.
- Reading a stored text goes back through `TranslatedText.of` with its field's limit, as `AccountName.of` does when an account is read. A text row with no translation fails loudly.
- `ListingBuilder` takes the account's `languages`, `Languages.DEFAULT` by default as `anAccount()`'s are, because `Listing.create` checks the texts against them; a test with English texts passes both languages to the account and the listing. `aText()` holds a text to the label's limit (80), the lowest, so whatever the builder writes can be read back.
- `TextId` is in `shared` beside the other ids, though no other module points at a text; `shared/values.md`, `shared/README.md` and `patterns/modules.md` list it. `domain.md` says a text belongs to one field: writing one `TranslatedText` in two fields would hit `text`'s primary key.
- The policy tests run over each of the four tables (`ListingRows` reaches a table by its name through the generated schema): rows can't be seen from another account, a row can't be copied into another account or moved to one (refused by row-level security), another account's rows can't be changed or deleted, and reading outside any account fails.
- The full `./gradlew check` ran out of memory in the test JVM (Gradle's default 512 MB heap). It showed as an `OutOfMemoryError` in `JooqClassesTest`, and in another run as context loads failing in `JobsTest`, `JobLogTest`, `SentryTest` and `RequestBoundaryTest`: Spring keeps about 35 test contexts, and this PR adds one. Agreed: the test task gets `maxHeapSize = "1g"`, and `patterns/testing.md` ("Running") says so. The two new test classes share one context.

- Agreed after review: the repository's reads take the account, `find(account, id)` and `findAll(account, ids)`, and every query filters by `account_id` as well as being held to it by the policies, as `patterns/tenancy.md` says. `persistence.md` and `application.md` show the signatures. `JooqAccountRepository` is unchanged; an account's id is the account.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/63
<!-- SECTION:FINAL_SUMMARY:END -->
