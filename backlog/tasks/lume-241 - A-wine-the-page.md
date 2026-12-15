---
id: LUME-241
title: 'A wine: the page'
status: To Do
assignee: []
created_date: '2026-12-15T00:44:56Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-239
  - LUME-240
type: feature
project: lume-cellar
ordinal: 199000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4 of Cellar: Shared catalogue, A wine's page.

Built from lume-cellar `pages/wine.md`. Designs: `#shop-wine`, `#shop-wine-no-photo`, `#shop-wine-no-notes`, `#shop-wine-no-whatsapp`.

Bumps the client to the version with "cellar: get a seller's wine". "All wines" links back; the title is "{producer} {name} {vintage} · {seller}", with no "NV" when there's no vintage. No Add until the Cart milestone.

Docs to update: doc-4, "Where it's used": lume-cellar's row.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A card opens its wine: photo, title, the facts (region, grapes and vintage, each when set, and alcohol, formatted in the page's language), the notes, each format with its price, "Prices include VAT.", and the sheet's link
- [ ] #2 "Ask on WhatsApp" opens a message about the wine, in the seller's language; without WhatsApp it isn't there
- [ ] #3 The wine's page has no `axe` violations
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
