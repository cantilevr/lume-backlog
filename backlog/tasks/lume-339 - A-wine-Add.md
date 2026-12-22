---
id: LUME-339
title: 'A wine: Add'
status: To Do
assignee: []
created_date: '2026-12-22T19:16:34Z'
updated_date: '2026-12-22T20:51:49Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-335
  - LUME-352
type: feature
project: lume-cellar
ordinal: 283000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A buyer puts a wine, in one of its formats, into the seller's cart.

Built from `patterns/cart.md` (the cookie; Server Actions; each action's reads; `addToCart`), `pages/wine.md`, `patterns/layout.md` (`QuantityStepper`, `features/cart`). Designs: `#shop-wine`, `#shop-wine-added`, `#shop-wine-no-whatsapp`.

- Bumps the client to the version with "cellar: a seller's wines by id" (LUME-335).
- Builds the cookie's model and its rewrite without gone lines, which every later cart action reuses.
- lume-cellar's `docs/README.md`, the Milestones section's first paragraph: drops "a wine's page shows its formats with their prices and no Add".
- doc-4's lume-cellar row has never had the wine's page (LUME-241's update didn't land), so this task's update adds it too.

Docs to update: doc-4, "Where it's used": lume-cellar's row gains a wine's page (its facts, formats and prices, the technical sheet, "Ask on WhatsApp") and Add, with a quantity from 1 to 99.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 On a wine's page of a seller with WhatsApp, each format has a quantity from 1 to 99 and Add; Add puts that many in the seller's cart, says "Added", and the quantity stays; a seller without WhatsApp has neither
- [ ] #2 Adding a format already in the cart adds to it, up to 99, and the line keeps its place; the cart lasts 30 days from its last change, for that seller's pages only
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
