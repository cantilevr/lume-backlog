---
id: LUME-143
title: 'cellar: change a wine'
status: Done
assignee: []
created_date: '2026-12-08T15:25:52Z'
updated_date: '2026-12-11T12:01:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-134
type: feature
project: lume-api
ordinal: 118000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Catalogue, A wine's page: change and remove.

Built from `use-cases/change-wine.md` and the change-wine flow in `application.md`. Builds `ChangeWine`, `ChangeWineRequest`, `WineStore.change`, `WineRepository`'s `lock` and `update`, `WineController`'s `PUT` and `WineChanged`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `PUT .../cellar/wines/{wineId}` replaces the facts, name, notes and offers, and answers the new version. A version that isn't the wine's is refused with `conflict.stale`.
- [x] #2 A `PUT` that changes nothing writes nothing and publishes nothing. A change that would leave a published wine incomplete is refused with 422 `cellar.wine.incomplete` and `missing`, and nothing is saved. An unknown wine is 404 `cellar.wine.not_found`.
- [x] #3 Offers kept by id keep their id. A published wine stays published, still holding what publishing needs.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/cellar/use-cases/change-wine.md` and the change-wine flow in `application.md`.

- **Web:** `ChangeWineRequest` (`version` required, the add form's fields, `offers` as `OfferRequest` with an optional `id`, typed `UUID?`, so a malformed one is the machinery's 400 `request.malformed` on `offers[i].id`). `AddWineRequest` and `ChangeWineRequest` share `WineFormRequest`, so `WineForm.facts` serves both; `WineForm.input` builds `listing`'s `ListingInput`. `WineController` gets `PUT /accounts/{accountId}/cellar/wines/{wineId}`, refusing also `conflict.stale`, `cellar.wine.not_found`, `cellar.wine.incomplete`, `listing.offer.not_found`, `listing.offer.repeated`.
- **Use case:** `ChangeWine` (`cellar:wines:change`), its `Command(account, wine, version, facts, listing: ListingInput)`, mapping listing's refusals through `ListingFields.onRequest`, answering `WineView`.
- **Store:** `WineStore.change` locks the wine with `lock(account, id)` (404 when none, 409 `conflict.stale` when the version differs), reads the account's languages, runs `WineOffers.check`, `wine.changeFacts(facts, WineListings.of(input, languages))` (refusing a published wine left incomplete before anything is written), then `ListingApi.change`. Only when the facts or the listing changed: `update` and `WineChanged`. It holds the lock, so `update` answering none is a bug: `checkNotNull`.
- **Repository:** `lock(account, id)` (`select ... for update`, filtered by the account as well as the policy, as `find` is, with grapes), and `update(wine): Wine?`, `update ... returning`, matching and raising the version, answering the stored wine or none when the version moved on. It rewrites the grapes only when they differ from the stored rows, and refuses `wine_grape_grape_key` as `insert` does.
- **Event:** `WineChanged(header, wine)`, no `subject` yet.
- **Platform:** `JsonConfig` refuses an empty string for a scalar type such as `UUID` (agreed after review).
- **Tests:** `ChangeWineTest` (use case), `ChangeWineWebTest`, `WineRepositoryTest.Update`, and a held-lock test: a save while another holds the wine waits, then gets `conflict.stale`. `WineBuilder.aPublishedWine()`, as `testing.md` describes, and `WineBuilder.update()`.
- **Docs:** `persistence.md` (`lock(account, id)`, `update` exist; `update` answers the wine), `application.md` (`update(wine) Wine?`), `web.md` and `change-wine.md` (a malformed offer id), `testing.md` (the new fixtures).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before coding: the offer id is a `UUID?` (400 `request.malformed` when it isn't one); `update` compares the stored grapes to decide whether to rewrite them, as `listing`'s `update` compares the stored listing; `update` answers the stored wine through `returning`, rather than a second read; the race of two saves is tested with a held row lock.
- `ChangeWine` answers `sheetUrl` none, as `AddWine` and `GetWine` do: the sheet, and `FileIntake.publicUrl` for it, come with LUME-155.
- The race test's holder raises the wine's version with a plain `update` in a fixture transaction (`WineRows.changingHeld`), not through `WineStore`: the store publishes an event, whose header needs a dispatched command. `waitingBehind` shows the second save really waited on the row before it was released.
- The published-incomplete check runs before `listing`'s own refusals (offer ids, unused languages), as `change-wine.md`'s flow orders them; the web layer's field refusals still come first.
- After the fresh review (second commit), agreed with the user:
  - `lock` takes the account, `lock(account, id)`, and filters by it as well as by the policy, as `patterns/tenancy.md` asks; `persistence.md`, `application.md` and `change-wine.md` follow.
  - `"id": ""` on an offer was read as null by Jackson, so the offer counted as new, dropping the old one, with a 200. `platform`'s `JsonConfig` now makes an empty string fail for every scalar type such as `UUID`, so it's 400 `request.field.malformed`, as `errors.md` says of a value of the wrong type; `platform/web/json.md` says so. This is the first UUID in a request body.
  - The listing-only change's test now checks `WineChanged` too; `web.md`'s intro names `WineFormRequest` and `ListingInput`.
- Following the docs' order: on a published wine, a name sent only in a language the account doesn't have is refused as `cellar.wine.incomplete` (`missing: [name]`), not `listing.language.unused`, since the incomplete check comes before `listing`'s refusals.
- In the full local run, `OpenApiTest` once failed with `HTTP/1.1 header parser received no bytes` (a connection error, not a spec difference); it passes alone and the spec is regenerated.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/74
<!-- SECTION:FINAL_SUMMARY:END -->
