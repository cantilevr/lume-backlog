---
id: LUME-152
title: 'listing: a listing''s photo'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:15Z'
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
- [ ] #1 `changePhoto` and `removePhoto` set and clear a listing's photo, which `get` answers as a public URL.
- [ ] #2 `photoRules` are PNG, JPEG or WebP, up to 5 MB, and the spec's photo schemas name their codes.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
