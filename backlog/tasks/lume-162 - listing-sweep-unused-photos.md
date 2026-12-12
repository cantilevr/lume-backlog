---
id: LUME-162
title: 'listing: sweep unused photos'
status: Done
assignee: []
created_date: '2026-12-08T15:26:40Z'
updated_date: '2026-12-12T17:31:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-161
type: feature
project: lume-api
ordinal: 137000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 7 of Cellar: Catalogue, Cleanups.

Built from listing `use-cases/sweep-unused-photos.md` and `jobs.md`. Builds `ListingPermissions`, with `PHOTOS_SWEEP` held by the system; `ListingReader.photosInUse`; `ListingRepository.photoKeys`; and `SweepUnusedPhotos`, and `UnusedPhotoSweep`, daily at 04:30 UTC under the lock `sweep-unused-photos`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Every day, in every account, photo files no listing points to, written a day or more ago, are deleted.
- [x] #2 A listing's current photo, and pending files, are never deleted.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/listing/use-cases/sweep-unused-photos.md`, `listing/jobs.md` and `listing/application.md`, as a copy of `account`'s logo sweep that uses `platform`'s `FileIntake` in place of `LogoFiles`.

- `ListingPermissions`, an `object` of `DeclaredPermissions` with `PHOTOS_SWEEP` (`listing:photos:sweep`) held only by the system, and a `ListingPermissionsConfig` bean, as `account`'s are.
- `ListingRepository.photoKeys(account)`: every listing's `photo_key` in the account, once each and none empty, filtered by the account and held to it by the policy. `JooqListingRepository` implements it.
- `ListingReader.photosInUse(@InAccount account)`: the repository's `photoKeys()`, read-only.
- `SweepUnusedPhotos`, a `CommandUseCase` with `Command(account) : Command<Unit>, ForAccount`: it runs `FileIntake.delete(FileIntake.unused(account, Module.LISTING, reader.photosInUse(account)))`.
- `UnusedPhotoSweep`, in `adapter/job`: `@Scheduled(cron = "${lume.photos.sweep-unused-cron:0 30 4 * * *}", zone = "UTC")`, `@SchedulerLock(name = "sweep-unused-photos")`, which sends one `SweepUnusedPhotos` for each of `AccountDirectory.openAccounts()`. The tests set the cron to `-`.
- Tests:
  - `UnusedPhotoSweepTest`, modelled on `UnusedLogoSweepTest`: across two accounts, unused files a day old or more are deleted, and a listing's photo, newer files and pending files are kept. Each account logs one `listing:photos:sweep`.
  - `ListingPermissionsTest`: `photos:sweep` is held by the system only.
  - The repository test covers `photoKeys`: one account's photos only, with listings that have no photo left out.
  - `MetricsTest`'s daily jobs include `sweep-unused-photos`.
- Docs: `docs/configuration.md` gains `lume.photos.sweep-unused-cron`, and `listing/jobs.md` names it, as agreed. The use case, application and persistence files are checked against the code, and `patterns/logging.md` is checked for the job's lock list.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The schedule is read from `lume.photos.sweep-unused-cron`, as the user agreed, like every other daily job. It's named in `docs/configuration.md`, `listing/jobs.md` and `platform/jobs/jobs.md`.
- The design showed `photoKeys()` with no account, relying on the policy alone. `patterns/tenancy.md` says every query filters by its account too, and the user chose `tenancy.md`, so it's `photoKeys(account)`, and `listing/application.md` and `persistence.md` now show it. `cellar`'s suggest, page and count still rely on the policy alone; that's for the user to take up separately.
- `openapi.json` is regenerated: its `Permission` enum gains `listing:photos:sweep`.
- `MetricsTest`'s daily jobs include `sweep-unused-photos`.
- Reviewed by a fresh-context reviewer: its three findings (the platform jobs table, the account filter, and duplicates removed twice) are fixed and settled.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/86
<!-- SECTION:FINAL_SUMMARY:END -->
