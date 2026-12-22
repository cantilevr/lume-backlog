---
id: LUME-348
title: 'The cart: wines no longer offered'
status: To Do
assignee: []
created_date: '2026-12-22T19:17:01Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-347
type: feature
project: lume-cellar
ordinal: 292000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A wine the seller unpublished, or a format they took away, leaves the cart, and the buyer is told.

Built from `patterns/cart.md` (gone lines leave the cookie at the next change), `pages/cart.md` (Some dropped, All gone). Designs: `#cart-dropped`, `#cart-all-gone`. The rewrite itself is LUME-339's.

Docs to update: doc-4, "Where it's used": lume-cellar's row: wines no longer offered leave the cart, saying so.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 When a wine is unpublished or a format no longer offered, the cart says "Some wines are no longer available and were removed from your cart." until its next change, after which the notice is gone
- [ ] #2 When every line is gone, the notice shows above the empty state
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
