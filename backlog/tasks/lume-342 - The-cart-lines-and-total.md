---
id: LUME-342
title: 'The cart: lines and total'
status: To Do
assignee: []
created_date: '2026-12-22T19:16:43Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-341
type: feature
project: lume-cellar
ordinal: 286000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`/{address}/cart`: what the buyer picked from this seller.

Built from `pages/cart.md`, `patterns/cart.md` (the order; the wines read afresh; the no-WhatsApp redirect), `patterns/language.md`, `patterns/testing.md`. Designs: `#cart`, `#cart-empty`, `#cart-one-language`.

- A line whose wine or format isn't answered is left out; the notice for it is LUME-348.
- A line's quantity is plain text until LUME-346, with no Remove until LUME-347.
- The title is "Cart · {seller}", "Carrinho · {seller}" in Portuguese.

Docs to update: doc-4, "Where it's used": lume-cellar's row gains the cart, `/{address}/cart`, its lines and total.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `/{address}/cart` lists the lines in the order added, at today's prices: photo and name linking to the wine, the format as it is now, the quantity, unit and line prices, and the total, marked VAT included
- [ ] #2 A cart with no line still offered, empty or all gone, says "Your cart is empty" with "See the wines", with no total and no Send; the lines' links and "See the wines" carry `?lang=`
- [ ] #3 A seller without WhatsApp redirects, 307, to the catalogue, keeping `?lang=`; when the API can't be read, the cart shows the error page
- [ ] #4 The cart is `noindex`, titled "Cart · {seller}", and has no axe violations
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
