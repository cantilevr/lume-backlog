---
id: LUME-149
title: 'cellar: publish and unpublish'
status: Done
assignee: []
created_date: '2026-12-08T15:26:07Z'
updated_date: '2026-12-11T14:39:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-144
type: feature
project: lume-api
ordinal: 124000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Catalogue, Publishing.

Built from `use-cases/publish-wine.md` and `unpublish-wine.md`. Builds `PublishWine`, `UnpublishWine`, `VersionRequest`, `WineStore`'s `publish` and `unpublish`, `WineController`'s `/published` endpoints, `WinePublished` and `WineUnpublished`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `PUT .../published` publishes a wine with a producer, a name, alcohol and a format. Otherwise it's refused with `cellar.wine.incomplete` and `missing`.
- [x] #2 `DELETE .../published` takes it back to a draft. Doing either twice writes nothing the second time.
- [x] #3 Publishing or unpublishing from a version that isn't the wine's is refused with `conflict.stale`, and an unknown wine with 404 `cellar.wine.not_found`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `use-cases/publish-wine.md`, `unpublish-wine.md`, and cellar's `application.md` and `web.md`. `Wine.publish(listing)` and `Wine.unpublish()` already exist in the domain, with the `cellar.wine.incomplete` refusal and its `missing`.

- **Events**: `WinePublished` and `WineUnpublished` in `cellar.events`, each an `AccountEvent` with the wine's id, like `WineChanged`.
- **`WineStore.publish(account, id, version)`**: `lockAt` (404 `cellar.wine.not_found`, 409 `conflict.stale`), reads the listing with `ListingApi.get`, `wine.publish(WineListings.of(listing, languages))`; when it changed, `wines.update` and publishes `WinePublished`; otherwise writes nothing. Answers a `WineRecord`.
- **`WineStore.unpublish(account, id, version)`**: the same, with `wine.unpublish()` and `WineUnpublished`.
- **`PublishWine` and `UnpublishWine`**: `CommandUseCase`s with `WINES_PUBLISH` / `WINES_UNPUBLISH`, answering `WineView.from(record, sheetUrl = null)` as `ChangeWine` does (the sheet comes with LUME-155).
- **Web**: `VersionRequest { version }`; `PUT .../wines/{wineId}/published` with it, and `DELETE .../wines/{wineId}/published?version=`, both answering 200 `WineResponse`, with their `@Refuses`. Regenerate `openapi.json`.
- **Tests**: `PublishWineTest` and `UnpublishWineTest` (use case: publishes, incomplete with `missing`, twice writes nothing and no event, stale, not found, product off, access denied, event published, idempotent retry); `PublishWineWebTest` and `UnpublishWineWebTest` (200 with the wine, 422 with `missing`, 409, 404, malformed version).
- **Docs**: cellar's `application.md`/`web.md` and the two use-case files checked against the code.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `Wine.publish` and `Wine.unpublish` were already in the domain (LUME-130), with the `cellar.wine.incomplete` refusal; this task wires them through `WineStore`.
- `unpublish` reads the listing too, though the rule doesn't need it, since the answer is the whole wine. `unpublish-wine.md`'s flow now shows that read.
- Both answer `sheetUrl = null`, as `ChangeWine` does, until the sheet comes with LUME-155.
- A name only in a language the account no longer has can't be written through `listing` (it refuses `listing.language.unused`), so its test drops the language afterwards with `AccountRows.rewriteLanguagesIn`, as `GetWineTest` does.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/76
<!-- SECTION:FINAL_SUMMARY:END -->
