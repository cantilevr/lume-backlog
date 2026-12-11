---
id: LUME-153
title: 'cellar: a wine''s photo'
status: In Progress
assignee: []
created_date: '2026-12-08T15:26:17Z'
updated_date: '2026-12-11T16:34:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `cellar/use-cases/prepare-photo-upload.md`, `change-photo.md`, `remove-photo.md`, cellar `web.md` and `application.md`, `platform/files/files.md` and `patterns/files.md`, after LUME-151 (`FileIntake`) and LUME-152 (`ListingApi.changePhoto`, `removePhoto`, `photoRules`, the `listing.photo.*` schemas).

- **`platform`'s web adapter:** `UploadResponse` moves from `account/internal/adapter/web` to `platform/web`; `AccountController` imports it from there. Account's and platform's web docs follow.
- **`WineStore.changePhoto(account, id, version, key)` and `removePhoto(account, id, version)`:** `lockAt` (404 `cellar.wine.not_found`, 409 `conflict.stale`), the account's languages, then `ListingApi.changePhoto` / `removePhoto`. When the `ListingChange` says it changed, `wines.update(wine)` raises the version and `WineChanged` is published; otherwise nothing is written, and the record answers the wine as it was.
- **Use cases, in `cellar`'s application:**
  - `PreparePhotoUpload` (query, `PHOTOS_UPLOAD`): `FileIntake.prepareUpload(account, listings.photoRules, contentType, size)`, its `InvalidValue` put on `contentType` (wrong type) or `size` (too large). It doesn't read the wine.
  - `ChangePhoto` (command, `PHOTOS_CHANGE`): `FileIntake.accept(account, Module.LISTING, pendingKey, photoRules)` outside any transaction, its `InvalidValue` put on `key`; then `WineStore.changePhoto`. Answers `WineView`.
  - `RemovePhoto` (command, `PHOTOS_REMOVE`): `WineStore.removePhoto`. Answers `WineView`.
  - The field wrapping is one small helper in `cellar`'s application, shared by both photo use cases (and the sheet's next).
- **Web:** `WineFileController` with the three photo endpoints; `PreparePhotoUploadRequest` (`contentType` → `listing.photo.content_type`, `size` → `listing.photo.size`); `FileRequest` (`version`, `key`, plain text). Each endpoint's `@Refuses` lists the `ListingCodes.PHOTO_*` it answers, `cellar.wine.not_found`, `conflict.stale`, and `server.unavailable` on the change.
- **Tests:** a use case test per use case (each variation and each Refusals row: not uploaded ×4 shapes, wrong type, too large, stale, not found, R2 unavailable with the claim released, remove with no photo writing nothing, `WineChanged` published), a web test per endpoint (an invalid field answered 422 on its field; a missing `?version=`), and `GetWine` / `ListWines` answering the photo's URL on `files.lumeserve.com`. The contract snapshot is regenerated.
- **Docs:** the three use case files and `web.md`/`application.md` checked against the code and corrected where they differ.
<!-- SECTION:PLAN:END -->
