---
id: LUME-343
title: The header's cart and count
status: Done
assignee: []
created_date: '2026-12-22T19:16:46Z'
updated_date: '2026-12-23T00:48:00Z'
labels:
  - cellar
milestone: m-5
dependencies:
  - LUME-342
type: feature
project: lume-cellar
ordinal: 287000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Every page of a seller links to the cart and says how much is in it.

Built from `patterns/cart.md` (the count; best-effort outside the cart), `patterns/layout.md` (the header's count, `SiteHeader`, `cartLink`), `patterns/language.md`, `pages/catalogue.md` and `pages/wine.md` (Calls), `patterns/testing.md` (end to end: a wine goes into the cart and the cart's link names it). Designs: `#catalogue`, `#catalogue-no-whatsapp`, `#shop-wine-added`, `#shop-wine-full` (99+).

- lume-cellar's `docs/README.md`, the Milestones section's first paragraph: drops "the header has no cart".

Docs to update: doc-4, "Where it's used": lume-cellar's row gains the header's cart and its count.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Every page of a seller with WhatsApp links to the cart, carrying `?lang=`, with the count of bottles and cases still offered: none at 0, "99+" above 99; its accessible name says the count
- [x] #2 The count goes up by the quantity Add adds, without a reload
- [x] #3 When the cart's wines can't be read, the catalogue and a wine's page still show, without a count
- [x] #4 A seller without WhatsApp has no cart link
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The header's cart and its count, from `patterns/cart.md` (the count; best-effort outside the cart), `patterns/layout.md` (the header's count, `SiteHeader`, `cartLink`), `patterns/language.md`, `pages/catalogue.md` and `pages/wine.md` (Calls), `patterns/testing.md`, and the designs `#catalogue`, `#catalogue-no-whatsapp`, `#shop-wine-added` and `#shop-wine-full`.

- **The count, read once per request.** `cart`'s `getCart` reads the cart's wines through React's `cache`, keyed by the address, the wine ids and the language, so the cart's page shares the shop layout's call. `cart` exports `cartCount(cart)`, the sum of the quantities of the lines still offered (`cartOf` already leaves gone lines out).
- **The layout.** `(shop)/layout.tsx`, for a seller with WhatsApp, reads `getCart` in the page's language and passes `count` to `SellerFrame`. When the call fails, whatever the failure, the layout logs it (an error line with the request's id) and sends it to Sentry, as a preview's photo that can't be fetched is (agreed with the user), and the header shows no count. The cart's own page calls the same cached `getCart`, so it still throws, for the error page. A seller that's gone (`undefined`) shows no count too. For a seller without WhatsApp the layout reads nothing and passes no cart.
- **The header.** `shop`'s `SellerFrame` and `SellerHeader` take a `cart` prop, `{ href, count }` or none, and `ui/`'s `SiteHeader` draws it as the design does: an outline button-styled `Link` to `/{address}/cart` with `?lang=` through `sellerPath`, with lucide's `ShoppingCart`, "Cart" beside it from `md` and the icon alone on phones, and a badge of the count, "99+" above 99, none at 0, hidden from screen readers. Its accessible name is `cartLink`, "Cart, {count}", or `cart`, "Cart", at 0.
- **Without a reload.** `addToCart` sets the cookie in a Server Action, so Next.js renders the page's tree again, layout included, and the header's count goes up by the quantity added.
- **Words.** `shop`'s `cartLink`, "Cart, {count}" / "Carrinho, {count}".
- **Tests.**
  - The layout's (Vitest + MSW, `test/app/shop-layout.test.tsx`): the link and its `?lang=`, the count, none at 0, "99+" above 99, its name, gone lines left out; no link for a seller without WhatsApp, which calls nothing; the page without a count, its error line and its Sentry event, when the cart's wines fail; the cart page still fails, sharing one call with the layout.
  - End to end: `wine.spec.ts`/`cart.spec.ts`, a wine goes into the cart and the cart's link names it, without a reload.
- **Docs.** `docs/README.md`, Milestones: drops "the header has no cart". `patterns/cart.md` and `patterns/rendering.md`: the count's failure is logged and in Sentry. `patterns/layout.md`: `SiteHeader`'s cart prop. `patterns/testing.md`: the layout's tests and the e2e.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- A failure of the count's call is logged and sent to Sentry before the page shows without it (agreed with the user). The line and the event come from a new `platform/observability/`'s `reportFailure`, which the preview's unfetchable photo now uses too, rather than a second copy of the same eight lines.
- `getCart` reads the wines through React's `cache`, keyed by the address, the ids joined into one string (`cache` compares arguments by identity) and the language. Vitest renders with React's client build, where `cache` doesn't memoize, so the shared call isn't testable there.
- On the cart's own page, the layout reports nothing when the call fails (`getCartCount`'s `onCartPage`, from `x-lume-url`'s path): the page shares the call and throws it, so `onRequestError` reports it once.
- Above 99, the link's name says the count as the badge shows it, "Carrinho, 99+", not "Carrinho, 124": axe's label-content-name-mismatch (WCAG 2.5.3) needs the visible text in the name (agreed with the user). `ui/`'s `shownCount` gives both. A space before the badge keeps "Carrinho" and the count separate words for axe.
- `docs/conventions.md` names `reportFailure` and its log line.
- `getCartCount` treats a seller gone between the layout's two calls (`getCart` answering undefined) as no count.
- The local e2e run was blocked: lume-console's e2e stack holds Mailpit's port 8025. CI runs the e2e suite.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/38
<!-- SECTION:FINAL_SUMMARY:END -->
