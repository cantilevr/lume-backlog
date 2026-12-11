---
id: LUME-153
title: 'cellar: a wine''s photo'
status: Done
assignee: []
created_date: '2026-12-08T15:26:17Z'
updated_date: '2026-12-11T16:59:00Z'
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
- [x] #1 The photo's upload, change and removal work as their docs say, each refused on its field (`contentType`, `size`, `key`).
- [x] #2 `GetWine` and the list answer the photo's URL on files.lumeserve.com.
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

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `FileIntake` throws `InvalidValue` with no field, so `FileRefusals.onField`, in `cellar`'s application service package, wraps it in a field error: `contentType` or `size` when preparing (by the code), `key` when changing. It's the shape `LogoFiles.onField` has, kept in `cellar` rather than `platform`, since `files.md` says the use case wraps it. The sheet's use cases will reuse it.
- `WineStore.changePhoto` and `removePhoto` share one private step, `changedListing`: read the account's languages, and only when the `ListingChange` says the listing changed, `wines.update(wine)` (raising the version) and `WineChanged`. Changing the photo always changes it, since `accept` writes a fresh key; removing one the wine doesn't have writes nothing.
- `PreparePhotoUpload.Query` carries the wine's id from the path, though it doesn't read the wine, as its doc says.
- `ChangePhoto` accepts the file before the store's transaction, so an unknown wine or a stale version is refused after the copy; the copy is left for `listing`'s sweep, as `change-photo.md` says.
- `WineBuilder.aWine` takes a `photo`, set through `ListingApi.changePhoto` in the same fixture command; `cellar/testing.md` follows.
- `prepare-photo-upload.md` shows `FileIntake.prepareUpload(..., PUBLIC)`; until Import, `FileIntake` takes no visibility (`platform/files/files.md`), so the call has none. The doc is left as the end state.
- In tests the public base is `https://files.test`; in production it's `lume.files.public-base-url`, `https://files.lumeserve.com` (`docs/configuration.md`). The tests check the URL is the file store's public URL of the stored key.

- Review (fresh-context reviewer, two rounds, all points settled): fixed `platform`'s README row and `files.md`'s bullet order; added `FileRefusals` and `ChangePhoto`'s dependencies to the diagrams; dropped tests that repeated `FileIntakeTest`, and file writes that reads don't need. The prepare Query keeps the wine's id: the controller must declare `{wineId}` for the spec, and its doc now says it isn't read.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/81
<!-- SECTION:FINAL_SUMMARY:END -->
