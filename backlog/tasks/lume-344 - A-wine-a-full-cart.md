---
id: LUME-344
title: 'A wine: a full cart'
status: Done
assignee: []
created_date: '2026-12-22T19:16:49Z'
updated_date: '2026-12-23T00:57:00Z'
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
- [x] #1 With 20 lines still offered, Add is disabled on formats not in the cart, with "Your cart is full: up to 20 different wines."; a format already in the cart still adds
- [x] #2 Add is enabled again once a line in the cart is no longer offered
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
A full cart on a wine's page, from `patterns/cart.md` (Limits: 20 lines, counting only the lines still offered), `pages/wine.md` (Cart full, `cartFull`), `patterns/testing.md`, and the design `#shop-wine-full`. LUME-341's `addToCart` already refuses a 21st line and renders the page again; this is what the buyer sees.

- **What's full.** `cart`'s model gets `isFull(lines)`, 20 lines or more, which `added` uses for its own refusal. `cart` exports `getFullCart(address, language)`: the formats of a full cart's lines (still offered, as `getCart`'s `cartOf` keeps them), or undefined for a cart with room. It reads `getCart`, the same `cache`d `?ids=` call the layout's count makes, so the page adds no call. When the call fails, it answers undefined, reporting nothing: the layout reports it, once, and Add is as usual (agreed with the user); the action itself then reads the API and shows `cartFailed` or refuses.
- **The page.** The wine's route passes `fullCart` (a `Format[]`, or none) to `WinePage`, beside `addToCart`; `wine` doesn't import `cart`. `OfferRow` disables Add on a format not among them; a format in the cart still adds. Under the formats, after "Prices include VAT.", `cartFull` "Your cart is full: up to 20 different wines.", as the design has it, whenever the cart is full.
- **Disabled Add.** `ui/`'s `AddForm` takes `disabled`, which its submit button joins with `pending`; the stepper stays usable, as in the design.
- **Enabled again.** A line no longer offered isn't counted (`cartOf` leaves it out), so a cart of 20 with one gone has room: Add is enabled, no note. After an Add that fills the cart, setting the cookie renders the page again, so the other formats disable at once; an Add refused as full calls `refresh()`, which does the same.
- **Tests.** `test/app/wine.test.tsx` (Vitest + MSW): 20 lines offered disable Add on the formats not in the cart, with `cartFull` in each language, and leave a format in the cart enabled; 20 lines with one no longer offered leave every Add enabled, without the note; 19 lines too; a failed `?ids=` leaves Add enabled, without the note. `isFull` is `added`'s own refusal, already covered by `test/features/cart/cart.test.ts`'s full cart.
- **Docs.** `patterns/cart.md` (the call on a wine's page is for the count and a full cart; its failure leaves Add as usual), `pages/wine.md` (Calls), `patterns/testing.md` (the page's test), `patterns/layout.md` (`AddForm`'s `disabled`, `OfferList`'s note).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- When the cart's wines can't be read on a wine's page, Add is as for a cart with room, with no note, and the failure is reported once, by the layout (agreed with the user). `getFullCart` shares the layout's `cache`d call, so the page adds no call and reports nothing itself.
- The note shows whenever the cart is full, even on a wine whose formats are all in the cart, as the design draws it: once, under "Prices include VAT.", through a `note` on `ui/`'s `OfferList`.
- Only Add is disabled; the stepper stays usable, as in the design.
- "A format already in the cart still adds" is two tests: on the page, its Add is enabled; in the action, `test/features/cart/add-to-cart.test.ts`'s "still adds to a line of a full cart". A page test can't run the action through to the cookie: `next/headers`' mock has no `set`.
- The e2e suite wasn't run locally; the change adds no e2e test. CI runs it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/39
<!-- SECTION:FINAL_SUMMARY:END -->
