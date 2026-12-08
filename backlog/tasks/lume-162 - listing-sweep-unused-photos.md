---
id: LUME-162
title: 'listing: sweep unused photos'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:40Z'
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
- [ ] #1 Every day, in every account, photo files no listing points to, written a day or more ago, are deleted.
- [ ] #2 A listing's current photo, and pending files, are never deleted.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
