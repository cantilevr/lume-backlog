---
id: LUME-346
title: 'The cart: a line''s quantity'
status: To Do
assignee: []
created_date: '2026-12-22T19:16:55Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-345
type: feature
project: lume-cellar
ordinal: 290000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The buyer changes how many of a line they want, on the cart.

Built from `patterns/cart.md` (Server Actions; `changeQuantity`; each loads the seller again; an action that can't read the API), `pages/cart.md` (the stepper), `patterns/layout.md` (`QuantityStepper` on the cart). Design: `#cart`. Reuses LUME-339's cookie rewrite.

Docs to update: doc-4, "Where it's used": lume-cellar's row: a line's quantity changes on the cart.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A line's quantity changes from 1 to 99, minus stopping at 1, and the total and the header's count follow
- [ ] #2 A change to a line another tab removed does nothing, and never adds it back
- [ ] #3 A change does nothing for a seller with Cellar off or without WhatsApp, or a quantity outside 1 to 99
- [ ] #4 When the API can't be read, nothing changes and the line says "Couldn't update the cart. Try again."
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
