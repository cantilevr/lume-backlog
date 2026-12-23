---
id: LUME-345
title: 'The cart: Send on WhatsApp'
status: Done
assignee: []
created_date: '2026-12-22T19:16:52Z'
updated_date: '2026-12-23T01:35:00Z'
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
- [x] #1 "Send on WhatsApp" opens WhatsApp to the seller with "Olá {seller}, gostaria de encomendar:" and a line per offered wine: quantity, producer and name, vintage, format, without prices
- [x] #2 The message is wholly in the seller's main language, names and labels included, whatever the page's
- [x] #3 The cart is unchanged after Send
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `cart`'s `message.ts`, at the feature's root as `wine`'s `ask.ts` is: `orderMessageOf(seller, cart)` writes the message in the seller's main language with next-intl's `createTranslator` from `cart`'s and `wine`'s messages: `messageIntro`, then a line per offered wine, `- {quantity} x {fullNameOf}, {offerSizeOf}`, joined by new lines; no prices. The page sends it with `shop`'s `whatsAppLink`, so `wa.me/{digits}?text={URL-encoded}`.
- The cart's page reads the cart again in the seller's language when the page's differs, one more `?ids=` call, so the names are the seller's own; when they're the same, the message is the page's own cart.
- `CartPage` takes the link and shows "Send on WhatsApp" (`send`) in `CartSummary`, under a divider, as the design's `#cart`: a `primary` `WhatsAppButton`, the box's width, opening in a new tab. It's a link, so Send changes nothing in the cart.
- Tests: the message in `test/features/cart/message.test.ts`; on the cart's page, the link to the seller, in the seller's language from a page in the other (both ways), with the second call, and none for an empty cart; in `e2e/cart.spec.ts`, Send opens `wa.me` with the message, and the cart is unchanged after it.
- Docs: `layout.md`'s seller's-language words, `CartSummary` and `WhatsAppButton`; `testing.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The second read is explicit, not left to React's `cache`: `cache` is a pass-through outside a server render, so the page's tests would count a call that production never makes, and the page would read the cart twice in one language. When the languages differ, both reads run at once; a seller gone between them is the catalogue's not-found, as for the first.
- Send is the design's primary button, the summary box's width: `WhatsAppButton` gains `primary`, the wine page's Ask staying outline. `CartSummary` gains an `action`, under a border rather than shadcn's `Separator`, which isn't installed.
- The message's lines are language-neutral (`- 6 x name, size`), so only `messageIntro` is a message; the size and the case's words are `wine`'s `offerSizeOf` and `caseOf` in the seller's language.
- Locally, the e2e suite ran against another project's running API stack, its ports taken; `e2e/cart.spec.ts` passes.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/41
<!-- SECTION:FINAL_SUMMARY:END -->
