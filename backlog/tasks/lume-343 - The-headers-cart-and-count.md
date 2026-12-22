---
id: LUME-343
title: The header's cart and count
status: To Do
assignee: []
created_date: '2026-12-22T19:16:46Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-342
type: feature
project: lume-cellar
ordinal: 287000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Every page of a seller links to the cart and says how much is in it.

Built from `patterns/cart.md` (the count; best-effort outside the cart), `patterns/layout.md` (the header's count, `SiteHeader`, `cartLink`), `patterns/language.md`, `pages/catalogue.md` and `pages/wine.md` (Calls), `patterns/testing.md` (end to end: a wine goes into the cart and the cart's link names it). Designs: `#catalogue`, `#catalogue-no-whatsapp`, `#shop-wine-added`, `#shop-wine-full` (99+).

- lume-cellar's `docs/README.md`, the Milestones section's first paragraph: drops "the header has no cart".

Docs to update: doc-4, "Where it's used": lume-cellar's row gains the header's cart and its count.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every page of a seller with WhatsApp links to the cart, carrying `?lang=`, with the count of bottles and cases still offered: none at 0, "99+" above 99; its accessible name says the count
- [ ] #2 The count goes up by the quantity Add adds, without a reload
- [ ] #3 When the cart's wines can't be read, the catalogue and a wine's page still show, without a count
- [ ] #4 A seller without WhatsApp has no cart link
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
