---
id: LUME-155
title: 'cellar: a wine''s technical sheet'
status: In Progress
assignee: []
created_date: '2026-12-08T15:26:22Z'
updated_date: '2026-12-12T01:29:00Z'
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
- [ ] #1 A PDF up to 10 MB is uploaded, set and removed as the docs say. Anything else is refused on its field.
- [ ] #2 Every `WineResponse` answers the sheet's URL in `sheetUrl`, which was `null` until now.
- [ ] #3 A stale version is refused with `conflict.stale`, an unknown wine with 404 `cellar.wine.not_found`, and when R2 doesn't answer it's 503 `server.unavailable`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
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
