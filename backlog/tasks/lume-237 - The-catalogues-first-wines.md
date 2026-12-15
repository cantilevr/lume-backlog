---
id: LUME-237
title: The catalogue's first wines
status: To Do
assignee: []
created_date: '2026-12-15T00:44:46Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-234
  - LUME-236
type: feature
project: lume-cellar
ordinal: 195000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Shared catalogue, A seller's catalogue opens.

Built from lume-cellar `pages/catalogue.md` (`SellerIntro`, the cards, none published), `patterns/rendering.md` (images). Designs: `#catalogue`, `#catalogue-none`, `#catalogue-no-photo`, `#catalogue-no-whatsapp`.

Bumps the client to the version with "cellar: list a seller's wines". The tab's title is "{seller} · Vinhos" / "{seller} · Wines". Cards aren't links until the wine's page.

Docs to update: doc-4, "Where it's used": lume-cellar's row.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Under the header: the seller's name as the page's title, and "Contact on WhatsApp" with its message in the seller's language, none without WhatsApp
- [ ] #2 The first 24 published wines show as cards (photo, producer, name and vintage, region), in the API's order
- [ ] #3 Photos are resized WebP; a wine without one shows a bottle; a seller with none published shows "No wines here yet"
- [ ] #4 The catalogue has no `axe` violations
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
