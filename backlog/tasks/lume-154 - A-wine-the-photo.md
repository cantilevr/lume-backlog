---
id: LUME-154
title: 'A wine: the photo'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:20Z'
updated_date: '2026-12-08T15:26:58Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-150
  - LUME-153
type: feature
project: lume-console
ordinal: 129000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4 of Cellar: Catalogue, Photos.

Built from `docs/pages/wine.md` (`PhotoField`, built as `LogoField` is) and `docs/pages/wines.md` (`WineThumbnail` shows the photo). Moves `upload-to-storage.ts` from `features/account/api` to `platform`, since `cellar` can't import another feature's `api/`. Designs: `#wine-photo-none` through `#wine-photo-no-permission`.

It bumps the client to the version with LUME-153, adding `listing.photo.wrong_type`, `too_large` and `not_uploaded`, and updates `docs/patterns/features.md` for the `upload-to-storage.ts` move, in this task's own pull request.

This task closes the slice. Check, in production: a photo uploaded in Console is served from files.lumeserve.com in Wines.

Docs to update: doc-4, the seller's flow: a wine: the photo.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An owner picks or drops a photo, sees it upload with "Saved" beside it once done, and it shows in the header and in Wines.
- [ ] #2 After saving a new wine opens its page, add-wine.md's "Saved" shows beside the photo's hint for 3 seconds.
- [ ] #3 A wrong type, too large, a failed upload, and removing, with its failure, show as designed. Without the photo's permissions there are no buttons. A 409 on the photo's buttons reloads the wine and shows the toast. An end-to-end test uploads a PNG and sees it in Wines.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
