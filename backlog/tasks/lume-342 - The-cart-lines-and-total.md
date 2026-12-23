---
id: LUME-342
title: 'The cart: lines and total'
status: Done
assignee: []
created_date: '2026-12-22T19:16:43Z'
updated_date: '2026-12-23T00:22:00Z'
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
- [x] #1 `/{address}/cart` lists the lines in the order added, at today's prices: photo and name linking to the wine, the format as it is now, the quantity, unit and line prices, and the total, marked VAT included
- [x] #2 A cart with no line still offered, empty or all gone, says "Your cart is empty" with "See the wines", with no total and no Send; the lines' links and "See the wines" carry `?lang=`
- [x] #3 A seller without WhatsApp redirects, 307, to the catalogue, keeping `?lang=`; when the API can't be read, the cart shows the error page
- [x] #4 The cart is `noindex`, titled "Cart · {seller}", and has no axe violations
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`/{address}/cart`, from `pages/cart.md`, `patterns/cart.md`, `patterns/language.md`, `patterns/testing.md` and the designs `#cart`, `#cart-empty` and `#cart-one-language`.

- **The cart's wines, read with their details.** `cart`'s `listWinesByIds` answers each wine's producer, name, vintage and photo, and its offers with their prices. It takes the language as optional: the cart page asks in the page's language; `addToCart` reads only ids and formats, so it asks in none, as the seller's call does. Its React `cache`, for LUME-343's header count to share the page's call, comes with LUME-343.
- **The lines, a pure model.** `cart`'s model gets `cartOf(lines, wines)`: the cookie's lines in their order, each with its wine and its offer as they are now, gone lines left out, and the total, the lines' sum.
- **The page.** `app/[address]/(shop)/cart/page.tsx` loads the seller. A seller without WhatsApp redirects, 307, to the catalogue, keeping `?lang=`. Otherwise the page reads the cookie strictly (`linesOf`), and calls `listWinesByIds` only when there's a line. A failure of that call is thrown, which gives the error page. `generateMetadata` gives the title "Cart · {seller}" / "Carrinho · {seller}" and `noindex`.
- **The components.** `cart`'s `CartPage` and `CartLine`, on new `ui/` parts, as the design draws them:
  - `LineList` / `LineItem`: a 64px photo, or a bottle, linking to the wine; the name as a link; "750 ml · 6 × 18,50 €" (the size through `wine`'s `offerSizeOf`, exported from its `index.ts`); and the line's price.
  - `CartSummary`: the total and "VAT included. The seller confirms prices and availability.". It's beside the lines from `md`, under them on phones.
  - The empty state is `EmptyState`, with "See the wines" as a primary `ButtonLink`, which gains a `default` variant, as the design has it.
  - The quantity shows only in the line's detail, `unitPrice`, until LUME-346 adds the stepper. There's no Remove until LUME-347, and no Send or Empty until LUME-345 and LUME-347.
- **Words.** `cart`'s `messages/` (`cartTitle`, `unitPrice`, `total`, `totalNote`, `emptyTitle`, `emptyBody`, `seeWines`), gathered by `app/i18n.ts`, and `shop`'s `cart`, "Cart" / "Carrinho", for the title.
- **Tests.**
  - The model: `cartOf`'s order, gone lines and total.
  - The page (Vitest + MSW, cookies mocked): the lines and the total; the links with `?lang=`; empty and all gone; the 307 keeping `?lang=`; the error when the API fails; the title and `noindex`.
  - End to end: `cart.spec.ts`, a wine added from its page, then the cart's title, its line, and no axe violations.
- **Docs.** `layout.md`: the new `ui/` parts, `ButtonLink`'s variant, `listWinesByIds`'s language. `testing.md`: the cart page's test and `cart.spec.ts`. `pages/cart.md` already describes the page.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `addToCart`'s call asks in no language: it reads only ids and formats (agreed with the user).
- Until LUME-346, a line's quantity is in its detail only, "6 × 18,50 €" (agreed with the user).
- `listWinesByIds` isn't cached yet: the cart page is its one caller in a request. The header's count, LUME-343, adds React's `cache` with the second caller and its test. An empty cart calls nothing (`getCart`).
- A seller without WhatsApp: the layout renders beside the page, so the page's redirect keeps `?lang=` only when it names one of the seller's languages, as the layout's would. Whichever of the two redirects Next.js sends, the buyer lands on a valid address.
- `wine`'s `fullNameOf` and `offerSizeOf` now take only the fields they read, so the cart's lines can use them through `wine`'s `index.ts`.
- `test/app/request.tsx`'s `next/headers` mock answers `cookies()` from the request's `Cookie` header.
- The e2e suite runs against the last build (`pnpm start` serves `.next/standalone`), so `pnpm build` comes first.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/37
<!-- SECTION:FINAL_SUMMARY:END -->
