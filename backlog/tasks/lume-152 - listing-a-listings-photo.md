---
id: LUME-152
title: 'listing: a listing''s photo'
status: Done
assignee: []
created_date: '2026-12-08T15:26:15Z'
updated_date: '2026-12-11T16:30:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-151
type: feature
project: lume-api
ordinal: 127000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4 of Cellar: Catalogue, Photos.

Built from listing `application.md` and `domain.md` (the photo). Builds: - `ListingApi.changePhoto`, `removePhoto` and `photoRules`; - the photo's value schemas, in `ListingValueSchemas`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `changePhoto` and `removePhoto` set and clear a listing's photo, which `get` answers as a public URL.
- [x] #2 `photoRules` are PNG, JPEG or WebP, up to 5 MB, and the spec's photo schemas name their codes.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- **Domain:** `Listing.photo` becomes changeable: `changePhoto(key)` sets it and `removePhoto()` clears it, each answering whether anything changed. `Listing.PHOTO_RULES` is the photo's `FileRules`: PNG, JPEG or WebP, up to 5242880 bytes, refused with `listing.photo.wrong_type`, `too_large` and `not_uploaded`, which join `ListingErrors` and `ListingCodes`.
- **Application:** `ListingStore.changePhoto` and `removePhoto` find the listing, change it, update only when it changed, and answer `Pair<Listing, Boolean>` as `change` does; `ListingApiImpl` answers `ListingChange`. `ListingApi.photoRules` is `Listing.PHOTO_RULES`.
- **Persistence:** `JooqListingRepository.update` writes `photo_key`.
- **Spec:** `ListingValueSchemas` declares `listing.photo.content_type` and `listing.photo.size`, with their codes, as the logo's.
- **Fixtures:** `aListing()` takes a `photo`.
- **Tests:** domain (`ListingTest`), repository (`ListingRepositoryTest`), front door (`ListingApiTest`: change, remove, public URL, not found), `ValueCodesTest` for the photo's schemas against `PHOTO_RULES`.
- **Spec:** `openapi.json` and `openapi-admin.json` regenerated.
- **Docs:** `listing/application.md` (the store answers a pair; agreed), `domain.md` (`PHOTO_RULES`), `persistence.md` (`update` writes the photo).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The store's `changePhoto`/`removePhoto` answer `Pair<Listing, Boolean>`, like `change`, not `ListingChange` as `application.md`'s diagram had: `ListingChange` holds `ListingDetails`, which only `FrontDoorTypes` builds. Agreed with the user; the diagram is corrected.
- `JooqListingRepository.update` didn't write `photo_key`; it does now, so a photo set or cleared is saved.
- `ListingStore`'s `change`, `changePhoto` and `removePhoto` share one private `changed` step: change the listing, `update` only when it changed.
- The photo's rules live in the domain, `Listing.PHOTO_RULES`, beside the other limits (agreed): `listing` has no file service, since the product accepts the file through `FileIntake`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/80
<!-- SECTION:FINAL_SUMMARY:END -->
