---
id: LUME-254
title: Link previews
status: To Do
assignee: []
created_date: '2026-12-15T00:45:31Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-253
type: feature
project: lume-cellar
ordinal: 212000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 8 of Cellar: Shared catalogue, Found and previewed.

Built from lume-cellar `patterns/search.md` (previews: the catalogue's og:image is its logo, none without one; WebP converted to PNG with `sharp` before `ImageResponse`).

Docs to update: doc-4, "Where it's used": lume-cellar's row.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A catalogue and a wine carry `og:` tags that chat apps read
- [ ] #2 A wine's preview is a 1200 x 630 PNG from its photo, or the seller's logo; the catalogue's is from the logo; a WebP photo or logo works too
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
