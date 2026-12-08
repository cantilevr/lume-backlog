---
id: LUME-155
title: 'cellar: a wine''s technical sheet'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:22Z'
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
