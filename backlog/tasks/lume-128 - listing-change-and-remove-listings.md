---
id: LUME-128
title: 'listing: change and remove listings'
status: Done
assignee: []
created_date: '2026-12-08T15:25:16Z'
updated_date: '2026-12-09T19:51:00Z'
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
- [x] #1 `change` keeps an offer sent with its id, its id unchanged; adds one sent without; drops the ones left out; and refuses an id the listing doesn't hold with `listing.offer.not_found` on `offers[i].id`.
- [x] #2 `change` keeps translations in languages the account no longer has. `get` of a removed listing is `LISTING_NOT_FOUND`.
- [x] #3 The spec has listing's value schemas, with their codes. Every number schema among them names its code in `x-codes`, so the client and the API give the same one.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from listing `application.md`, `domain.md` and `persistence.md`.

**Domain**
- `Listing` takes the `Account` shape: `name`, `description` and `offers` become `var … private set`, and each change answers whether anything changed.
- `Listing.change(edit, languages): Boolean` refuses everything that spans the listing, all together, as one `Invalid`: a text in a language the account lacks (`name.en`, `offers[1].label.en`), a kept offer's id the listing doesn't hold (`listing.offer.not_found` on `offers[i].id`) or sent a second time (`listing.offer.repeated`, new), too many offers, two alike (`offers`). Then it applies `rename`, `changeDescription` and `changeOffers`, which stay public and answer whether each changed.
- `ListingEdit(name, description, offers: List<EditedOffer>)`, where `EditedOffer` is `Kept(offer)` or `Added(offer)`. `FrontDoorTypes` maps an offer sent with an id to `Kept` and one without to `Added`, with `OfferId.new(clock)`, so ids are still given before the domain runs and the domain alone refuses an unknown id.
- `TranslatedText.keeping(old, languages)`: the new text, with the old one's translations in languages the account no longer has added back, and the old text's id when there was one. Clearing a text that has hidden translations keeps those (`{pt, en}` with English removed, sent empty → `{en}`, which shows as none). A kept offer's label keeps its text the same way.
- Comparing for "changed" uses the values, not the text ids.

**Application**
- `ListingApi.change(account, listing, ListingInput, languages): ListingChange` and `remove(account, listing)`; `ListingInput`, `OfferInput` (with `id: OfferId?`) and `ListingChange(listing, changed)` in the front door.
- `ListingStore.change` finds the listing (`listing.not_found` if it's missing), calls `Listing.change`, and calls `update` only when something changed, answering the listing and whether it changed; `ListingApiImpl` maps that to `ListingChange`. `update` answering false fails loudly. `remove` refuses a missing listing with `listing.not_found` and deletes it.
- `ListingRules` and `ListingCodes` are front-door `object`s with `const val`s, so a controller's `@Refuses` can name `ListingCodes.*`. There's no `ListingApi.rules`. `ListingCodes` holds every code `listing` refuses with today; LUME-152 adds the photo codes.

**Persistence**
- `update(listing)` matches and raises the version. It updates the offers as a set: kept ids are updated in place, new ones inserted, missing ones deleted with their label's text, and positions rewritten (the constraint is deferred). A changed text has its translations rewritten, a new one is inserted, and one set to none is deleted after the row stops pointing at it.
- `delete(listing)` deletes the listing and its offers (through the cascade), then every text the listing owned.

**Spec**
- `ListingValueSchemas` in `adapter/web`: `listing.name` (`maxLength` 120), `listing.description` (2000), `listing.label` (80), `listing.offer.units` (`minimum` 1, `x-codes` `too_small` → `listing.offer.units_invalid`), `listing.offer.volume` (`minimum` 1, `x-codes` `too_small` → `listing.quantity.invalid`). `openapi.json` gains them.

**Tests**
- Domain: `ListingTest` (change: kept/added/dropped offers, ids unchanged, not_found on `offers[i].id`, refusals together, nothing changed answers false), `TranslatedTextTest` (`keeping`).
- `ListingRepositoryTest`: update (offers as a set, positions swap, texts rewritten and deleted, version check) and delete (texts gone).
- `ListingApiTest`: change keeps hidden translations; `get` after `remove` is `LISTING_NOT_FOUND`.
- `ValueCodesTest`: listing's text and number schemas name the codes the domain refuses with.

**Docs**: listing `domain.md`, `application.md`, `persistence.md` and `testing.md` follow the code. Outside lume-api, cellar `web.md` "from `ListingApi.rules.codes`" becomes `ListingCodes`; that's lume-api's own doc, so it's changed here too.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: a single `Listing.change` that refuses all together; `EditedOffer.Kept/Added` to tell new offers from kept ones; clearing a text keeps its hidden translations; `ListingRules`/`ListingCodes` are front-door objects with consts and `ListingApi` has no `rules`, since `@Refuses` needs constants; an offer id sent twice is refused with a new code, `listing.offer.repeated`, on the repeat's `offers[i].id`.
- `TranslatedText.keeping` is a companion function, `keeping(text, old, languages)`, since the new text may be none (a cleared field). It keeps the old text's id, so a text sent again with the same values equals the stored one and "changed" is decided by values; the repository rewrites a kept text's translations under the same id.
- `Kept` and `Added` are value classes: the structural rule wants a one-field class to be one.
- `ListingRules` has no `codes` property: nothing reads it once controllers name `ListingCodes` directly. `ListingRulesTest` checks `ListingCodes` holds exactly `ListingErrors`' codes and `ListingRules` the domain's limits.
- `ListingStore.change` answers `Pair<Listing, Boolean>`: the store can't build `ListingDetails` (that's `FrontDoorTypes`), so `ListingApiImpl` builds `ListingChange`. `ListingRepository.delete` takes the listing, not its id, since it needs the texts' ids to delete them.
- `update` answers false before writing anything when the stored version moved on; it inserts new texts before rows point at them, updates the listing's row once (texts' ids and version, where the version still matches, failing loudly if it moved on in between), updates a kept offer only when it or its position changed, and deletes dropped texts last. Every statement filters by the account as well as the id, as `tenancy.md` asks.
- Both spec files gain the five schemas: value schemas go into every group, as `account.name` already does in `openapi-admin.json`.
- lume-api docs changed here: listing `domain.md`, `application.md`, `persistence.md`, `testing.md`; cellar `web.md` (`ListingCodes` instead of `ListingApi.rules.codes`) and `use-cases/change-wine.md` (`listing.offer.repeated`); platform `web/openapi.md` (the listing schemas' rows).
- A fresh review found no high-severity bugs; it confirmed the text and foreign-key ordering, the deferred position swap and the stale version with a scratch test. Applied: unchanged rows (the listing's second write, untouched offers) are no longer updated, so the history holds only what changed; every new query filters by account; `EditedOffer` is chosen between with an exhaustive `when`; tests for a kept offer's label added, cleared and left with hidden languages only, for one price change writing only its two rows, for a stale version leaving offers untouched, for "unchanged" leaving the version as it was, for `rename`/`changeDescription`/`changeOffers` refusing alone, and for `change` of another account's listing and a repeated id through the front door; `persistence.md`'s `update` wording and the README's `ListingRules`/`ListingCodes` row.
- Agreed after the review: the duplicate check compares the offers as sent, so two offers differing only in a hidden language are refused as `listing.offer.duplicate` until the seller tells them apart. `domain.md` says so, and `ListingTest` covers it.
- For later: Console's `add-wine.md` lists `listing.offer.not_found`'s sentence; `listing.offer.repeated` needs one when Console's wine page sends offers (LUME-145). Console never sends a repeat, so it can be generic.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/66
<!-- SECTION:FINAL_SUMMARY:END -->
