---
id: LUME-143
title: 'cellar: change a wine'
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:52Z'
updated_date: '2026-12-11T11:32:00Z'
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
- [ ] #1 `PUT .../cellar/wines/{wineId}` replaces the facts, name, notes and offers, and answers the new version. A version that isn't the wine's is refused with `conflict.stale`.
- [ ] #2 A `PUT` that changes nothing writes nothing and publishes nothing. A change that would leave a published wine incomplete is refused with 422 `cellar.wine.incomplete` and `missing`, and nothing is saved. An unknown wine is 404 `cellar.wine.not_found`.
- [ ] #3 Offers kept by id keep their id. A published wine stays published, still holding what publishing needs.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/cellar/use-cases/change-wine.md` and the change-wine flow in `application.md`.

- **Web:** `ChangeWineRequest` (`version` required, the add form's fields, `offers` as `OfferRequest` with an optional `id`, typed `UUID?`, so a malformed one is the machinery's 400 `request.malformed` on `offers[i].id`). `AddWineRequest` and `ChangeWineRequest` share one interface for the facts, so `WineForm.facts` serves both; `WineForm.input` builds `listing`'s `ListingInput`. `WineController` gets `PUT /accounts/{accountId}/cellar/wines/{wineId}`, refusing also `conflict.stale`, `cellar.wine.not_found`, `cellar.wine.incomplete`, `listing.offer.not_found`, `listing.offer.repeated`.
- **Use case:** `ChangeWine` (`cellar:wines:change`), its `Command(account, wine, version, facts, listing: ListingInput)`, mapping listing's refusals through `ListingFields.onRequest`, answering `WineView`.
- **Store:** `WineStore.change` locks the wine (404 when none, 409 `conflict.stale` when the version differs), reads the account's languages, runs `WineOffers.check`, `wine.changeFacts(facts, WineListings.of(input, languages))` (refusing a published wine left incomplete before anything is written), then `ListingApi.change`. Only when the facts or the listing changed: `update` and `WineChanged`.
- **Repository:** `lock(id)` (`select ... for update`, with grapes), and `update(wine): Wine?`, `update ... returning`, matching and raising the version, answering the stored wine or none when the version moved on. It rewrites the grapes only when they differ from the stored rows, and refuses `wine_grape_grape_key` as `insert` does.
- **Event:** `WineChanged(header, wine)`, no `subject` yet.
- **Tests:** `ChangeWineTest` (use case), `ChangeWineWebTest`, repository tests for `lock` and `update`, and a held-lock test: a save while another holds the wine waits, then gets `conflict.stale`. A `WineBuilder.aPublishedWine()` fixture, as `testing.md` describes.
- **Docs:** `persistence.md` (`lock`, `update` exist; `update` answers the wine), `application.md` (`update(wine) Wine?`), `change-wine.md` (a malformed offer id).
<!-- SECTION:PLAN:END -->
