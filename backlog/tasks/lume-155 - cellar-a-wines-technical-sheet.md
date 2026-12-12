---
id: LUME-155
title: 'cellar: a wine''s technical sheet'
status: Done
assignee: []
created_date: '2026-12-08T15:26:22Z'
updated_date: '2026-12-12T02:06:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-153
type: feature
project: lume-api
ordinal: 130000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5 of Cellar: Catalogue, Technical sheets.

Built from `use-cases/prepare-sheet-upload.md`, `change-sheet.md` and `remove-sheet.md`. Builds: - `PrepareSheetUpload`, `ChangeSheet` and `RemoveSheet`; - `WineFileController`'s sheet endpoints, `PrepareSheetUploadRequest` and `FileRequest`'s use here; - `WineStore.changeSheet` and `removeSheet`, `Wine.changeSheet` and `removeSheet`; - the sheet's `FileRules`, its `cellar.sheet.*` codes, and its value schemas.

It goes back through every use case answering a `WineView`, to fill `sheetUrl` with `FileIntake.publicUrl`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A PDF up to 10 MB is uploaded, set and removed as the docs say. Anything else is refused on its field.
- [x] #2 Every `WineResponse` answers the sheet's URL in `sheetUrl`, which was `null` until now.
- [x] #3 A stale version is refused with `conflict.stale`, an unknown wine with 404 `cellar.wine.not_found`, and when R2 doesn't answer it's 503 `server.unavailable`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `cellar/use-cases/prepare-sheet-upload.md`, `change-sheet.md`, `remove-sheet.md`, cellar `domain.md`, `application.md`, `web.md`, `persistence.md` and `testing.md`, and `patterns/files.md`, after LUME-153 (the photo's use cases, `WineFileController`, `FileRefusals`, `FileRequest`).

- **Domain:** `Wine` gets `sheet: FileKey?`, `changeSheet(key)` and `removeSheet()`, each answering whether it changed. The sheet's `FileRules`, `Wine.SHEET_RULES`: PDF, up to 10485760 bytes, with `cellar.sheet.wrong_type`, `too_large` and `not_uploaded` in `CellarErrors`.
- **Persistence:** `JooqWineRepository` reads `sheet_key` in `find`, `lock` and `page`, and writes it in `insert` and `update` (the column is already there).
- **`WineStore.changeSheet(account, id, version, key)` and `removeSheet(account, id, version)`:** `lockAt`, then `wine.changeSheet` / `removeSheet`; when it changed, `wines.update` raises the version and `WineChanged` is published, else nothing is written. They answer a `WineRecord`, the listing read with `ListingApi.get`.
- **Use cases:**
  - `PrepareSheetUpload` (query, `SHEETS_UPLOAD`): `FileIntake.prepareUpload(account, Wine.SHEET_RULES, contentType, size)`, refusals on `contentType` / `size` through `FileRefusals.onField`.
  - `ChangeSheet` (command, `SHEETS_CHANGE`): `FileIntake.accept(account, Module.CELLAR, pendingKey, SHEET_RULES)` outside any transaction, refusal on `key`; then `WineStore.changeSheet`.
  - `RemoveSheet` (command, `SHEETS_REMOVE`): `WineStore.removeSheet`.
  - Every use case answering a `WineView` (`AddWine`, `ChangeWine`, `PublishWine`, `UnpublishWine`, `GetWine`, `ListWines`, `ChangePhoto`, `RemovePhoto`, and the sheet's two) fills `sheetUrl` with `FileIntake.publicUrl(wine.sheet)`, `null` without a sheet.
- **Web:** `WineFileController`'s three sheet endpoints; `PrepareSheetUploadRequest` (`contentType` → `cellar.sheet.content_type`, `size` → `cellar.sheet.size`), `FileRequest` reused for the change. `CellarValueSchemas` declares both schemas from `SHEET_RULES`. `@Refuses` lists the `cellar.sheet.*` codes, `conflict.stale`, `cellar.wine.not_found`, and `server.unavailable` on the change.
- **Tests:** `WineTest` for the domain; a use case test per sheet use case (each refusal row; remove with no sheet writes nothing; `WineChanged`; R2 unavailable with the claim released); a web test for the three endpoints; `GetWine` / `ListWines` answering the sheet's URL; `WineRepositoryTest` round-tripping the sheet; `WineBuilder` takes a `sheet`. The contract snapshot is regenerated.
- **Docs:** the three use case files, `domain.md`, `application.md`, `web.md`, `persistence.md`, `testing.md` checked against the code; the "until the technical sheet's task" note in `add-wine.md` goes.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `Wine` gets `sheet: FileKey?` in its constructor, between `facts` and `status`; `Wine.add` starts with none. `SHEET_RULES` lives on `Wine`'s companion, as `Listing.PHOTO_RULES` does on the listing's, and `CellarValueSchemas` reads it for `cellar.sheet.content_type` and `cellar.sheet.size`.
- `WineStore.changeSheet` / `removeSheet` share one private step, `changedWine(wine, changed)`, beside the photo's `changedListing`: it reads the listing with `ListingApi.get` (the record needs it) and writes and publishes only when the wine's own change says it changed. Changing the sheet always changes it, since `accept` writes a fresh key.
- `JooqWineRepository` writes `sheet_key` in `insert` and `update`, and reads it everywhere a wine is read, so a change to a wine's facts, photo or status keeps its sheet.
- Each use case answering a `WineView` builds `sheetUrl` as `record.wine.sheet?.let { intake.publicUrl(it).toString() }`, as the use-case docs show (`--> FileIntake : publicUrl, for the sheet`).
- `ChangeSheetTest`, `RemoveSheetTest`, `PrepareSheetUploadTest` and `WineSheetWebTest` follow the photo's tests one for one, with PDF bytes (`FileBytes.PDF`) and `cellar`'s prefix.
- Docs: the sheet's three use-case files get the `Wine.SHEET_RULES` name, `ChangeSheet`'s class diagram, and the store's `ListingApi.get` in their flows; the flows of every other use case answering a wine show `FileIntake.publicUrl`; `add-wine.md`'s "until the sheet's task" note goes; `domain.md`, `application.md`, `web.md` and `testing.md` describe `SHEET_RULES`, the store's two methods, where the sheet's URL is made, the schemas and `WineBuilder`'s `sheet`.
- Review (fresh-context reviewer, two rounds, all points settled): added `FileIntake.publicUrl` to the flows of `remove-sheet.md`, `change-wine.md` and `add-wine.md`. The one-line `sheetUrl` expression stays in each use case, as `application.md` and the use-case diagrams settle; a shared helper would be a docs change.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/82
<!-- SECTION:FINAL_SUMMARY:END -->
