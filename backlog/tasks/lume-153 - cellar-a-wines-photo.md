---
id: LUME-153
title: 'cellar: a wine''s photo'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:17Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-152
type: feature
project: lume-api
ordinal: 128000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4 of Cellar: Catalogue, Photos.

Built from `use-cases/prepare-photo-upload.md`, `change-photo.md`, `remove-photo.md` and cellar `web.md`. Builds: - `PreparePhotoUpload`, `ChangePhoto` and `RemovePhoto`; - `WineFileController`'s photo endpoints, `PreparePhotoUploadRequest` with its schemas, and `FileRequest`; - `WineStore.changePhoto` and `removePhoto`; - `UploadResponse`, moved from `account`'s web adapter to `platform`'s, so both modules answer the one schema.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The photo's upload, change and removal work as their docs say, each refused on its field (`contentType`, `size`, `key`).
- [ ] #2 `GetWine` and the list answer the photo's URL on files.lumeserve.com.
- [ ] #3 A stale version is refused with `conflict.stale`, an unknown wine with 404 `cellar.wine.not_found`, and when R2 doesn't answer it's 503 `server.unavailable`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
