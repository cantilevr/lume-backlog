---
id: LUME-344
title: 'A wine: a full cart'
status: To Do
assignee: []
created_date: '2026-12-22T19:16:49Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-343
type: feature
project: lume-cellar
ordinal: 288000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A cart holds 20 different wines at most, which keeps the WhatsApp link workable.

Built from `patterns/cart.md` (limits), `pages/wine.md` (Cart full, `cartFull`). Design: `#shop-wine-full`. The server's refusal is LUME-341's; this is what the buyer sees.

Docs to update: doc-4, "Where it's used": lume-cellar's row: up to 20 different wines.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 With 20 lines still offered, Add is disabled on formats not in the cart, with "Your cart is full: up to 20 different wines."; a format already in the cart still adds
- [ ] #2 Add is enabled again once a line in the cart is no longer offered
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
