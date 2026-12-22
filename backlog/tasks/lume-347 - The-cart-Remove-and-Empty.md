---
id: LUME-347
title: 'The cart: Remove and Empty'
status: To Do
assignee: []
created_date: '2026-12-22T19:16:58Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-346
type: feature
project: lume-cellar
ordinal: 291000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The buyer takes a line away, or starts again.

Built from `patterns/cart.md` (`removeLine`; `emptyCart`, which calls nothing), `pages/cart.md` (Remove, "Empty the cart"). Design: `#cart`.

Docs to update: doc-4, "Where it's used": lume-cellar's row: Remove and "Empty the cart".
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Remove takes a line away, and the total and the header's count follow; removing a line another tab removed does nothing
- [ ] #2 Remove does nothing for a seller with Cellar off or without WhatsApp, and when the API can't be read the line says "Couldn't update the cart. Try again."
- [ ] #3 "Empty the cart" empties that seller's cart without asking, calling nothing
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
