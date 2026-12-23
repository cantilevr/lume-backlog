---
id: LUME-345
title: 'The cart: Send on WhatsApp'
status: In Progress
assignee: []
created_date: '2026-12-22T19:16:52Z'
updated_date: '2026-12-23T01:25:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `cart`'s `send.ts`, at the feature's root as `wine`'s `ask.ts` is: `sendLink(seller, cart)` writes the message in the seller's main language with next-intl's `createTranslator` from `cart`'s and `wine`'s messages: `messageIntro`, then a line per offered wine, `- {quantity} x {fullNameOf}, {offerSizeOf}`, joined by new lines; no prices. It's `shop`'s `whatsAppLink`, so `wa.me/{digits}?text={URL-encoded}`.
- The cart's page reads the cart again in the seller's language, `getCart(address, mainLanguageOf(seller))`: React's `cache` makes it the page's own call when the languages are the same, and one more `?ids=` call when they differ, so the names are the seller's own.
- `CartPage` takes the link and shows "Send on WhatsApp" (`send`) in `CartSummary`, under a divider, as the design's `#cart`: a primary `WhatsAppButton`, the box's width, opening in a new tab. It's a link, so Send changes nothing in the cart.
- Tests: the message and its link in `test/features/cart/send.test.ts`; on the cart's page, the link in the seller's language from an English page, with the second call, and none in the empty cart; in `e2e/cart.spec.ts`, Send opens `wa.me` with the message, and the cart is unchanged after it.
- Docs: `layout.md`'s `CartSummary` and `WhatsAppButton`, `testing.md`.
<!-- SECTION:PLAN:END -->
