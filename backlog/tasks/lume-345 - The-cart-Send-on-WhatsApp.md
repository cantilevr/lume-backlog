---
id: LUME-345
title: 'The cart: Send on WhatsApp'
status: To Do
assignee: []
created_date: '2026-12-22T19:16:52Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-344
type: feature
project: lume-cellar
ordinal: 289000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The cart reaches the seller as a WhatsApp message; lume keeps no orders.

Built from `patterns/cart.md` (the message, wholly in the seller's language), `pages/cart.md` (Send). Design: `#cart`.

Docs to update: doc-4, "Where it's used": lume-cellar's row gains "Send on WhatsApp" and the message.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 "Send on WhatsApp" opens WhatsApp to the seller with "Olá {seller}, gostaria de encomendar:" and a line per offered wine: quantity, producer and name, vintage, format, without prices
- [ ] #2 The message is wholly in the seller's main language, names and labels included, whatever the page's
- [ ] #3 The cart is unchanged after Send
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
