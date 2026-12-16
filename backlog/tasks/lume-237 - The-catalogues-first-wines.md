---
id: LUME-237
title: The catalogue's first wines
status: Done
assignee: []
created_date: '2026-12-15T00:44:46Z'
updated_date: '2026-12-16T01:09:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-234
  - LUME-236
type: feature
project: lume-cellar
ordinal: 195000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Shared catalogue, A seller's catalogue opens.

Built from lume-cellar `pages/catalogue.md` (`SellerIntro`, the cards, none published), `patterns/rendering.md` (images). Designs: `#catalogue`, `#catalogue-none`, `#catalogue-no-photo`, `#catalogue-no-whatsapp`.

Bumps the client to the version with "cellar: list a seller's wines". The tab's title is "{seller} · Vinhos" / "{seller} · Wines". Cards aren't links until the wine's page.

Docs to update: doc-4, "Where it's used": lume-cellar's row.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Under the header: the seller's name as the page's title, and "Contact on WhatsApp" with its message in the seller's language, none without WhatsApp
- [x] #2 The first 24 published wines show as cards (photo, producer, name and vintage, region), in the API's order
- [x] #3 Photos are resized WebP; a wine without one shows a bottle; a seller with none published shows "No wines here yet"
- [x] #4 The catalogue has no `axe` violations
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-237, lume-cellar `docs/pages/catalogue.md` (`SellerIntro`, the cards, none published), `docs/patterns/rendering.md` (images, the calls in parallel), `docs/patterns/layout.md`, `docs/patterns/language.md`, `docs/patterns/cart.md` (the `wa.me` link), `docs/patterns/testing.md`, the designs `#catalogue`, `#catalogue-none`, `#catalogue-no-photo` and `#catalogue-no-whatsapp` (lume-designs `src/cellar/Pages.tsx`, `Catalogue`), and lume-api's `list-seller-wines.md` and `web.md` (`SellerResponse`, `PublicWineResponse`).

- **The client** goes to 4.13.0, the version with `listSellerWines`.
- **`shop`:** `Seller` gains `whatsapp`. Its model gets `whatsAppLink(number, message)`: `https://wa.me/{digits only}?text={the message, URL-encoded}`, as `cart.md` says, for the catalogue now and the wine's page and the cart later.
- **`catalogue`, a new feature:**
  - `model/wine.ts`: `Wine`, what a card shows, `{ id, producer, name, vintage, region, photoUrl }`.
  - `api/list-wines.ts`: `listWines(address, language)`, `limit=24`, with `Accept-Language` set to the page's language, uncached, the address encoded as `getSeller` does. It answers the wines, or none for 404 `cellar.seller.not_found`, after which the page calls `notFound()`. Anything else is thrown, for the error page.
  - `components/`:
    - `SellerIntro`: the seller's name as the page's `h1`, and "Contact on WhatsApp", with no button when the seller has no WhatsApp.
    - `WineCard`: photo, producer, name and vintage, region. Not a link yet.
    - `Catalogue`: `SellerIntro`, then the `CardGrid`, or `EmptyState` "No wines here yet" / "{seller} hasn't published any wines yet."
  - `contact.ts`, at the feature's root: `contactLink(seller)`, the `wa.me` link with "Olá {seller}, vi os vossos vinhos no lume." in the seller's main language, through next-intl's `createTranslator`; none without WhatsApp. The page passes it to `Catalogue`.
  - `messages/`: `wines`, `contact`, `contactMessage`, `emptyTitle`, `emptyBody`, gathered by `app/i18n.ts` under `catalogue`.
- **`app/[address]/(shop)/page.tsx`:** reads the seller (through `getSeller`'s per-request `cache`), then the wines in the page's language. Its `generateMetadata` gives the title "{seller} · Vinhos" / "{seller} · Wines".
- **`ui/`:**
  - `PageIntro`: a page's `h1` with an action beside it, or under it on phones.
  - `WhatsAppButton`: an outline link-button with lucide's `MessageCircle`, opening in a new tab.
  - `CardGrid`: 2 columns on phones, 4 from `md`.
  - `ProductCard`: a 3:4 photo through `next/image`, fitted whole on a muted background, or lucide's `BottleWine` without one. `sizes` keeps a card's photo at most 480px wide; an `eager` option loads it eagerly.
  - `EmptyState`, on shadcn's `Empty`.
- **Images:** `next.config`'s `images.formats: ['image/webp']` and `minimumCacheTTL` of 30 days, as `rendering.md` says. The first 8 cards load their photo eagerly (one screen and one more), the rest lazily.
- **Tests:**
  - Vitest page tests with MSW: the intro and the contact link's `href`, with the message in the seller's main language even on an English page; no link without WhatsApp; the call asks `limit=24` in the page's language; the cards in the API's order, a wine without a vintage or region, a photo through `/_next/image` at most 480px wide, a bottle without one, the first 8 eager; none published; the title; 404 from the wines' call.
  - Playwright: `e2e/api-stub.ts` also answers one seller, `casa-ferreira`, and its wines (photos left out, since the optimiser can't reach `files.lumeserve.com` in CI), and `/casa-ferreira` has no `axe` violations.
- **Docs:** `patterns/layout.md` (the `ui/` rows: `PageIntro`, `WhatsAppButton`'s icon, `ProductCard`'s bottle and eager photos; words in the seller's language), `patterns/rendering.md` (the first 8 eager), `patterns/testing.md` (the stub's seller).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Agreed with the user before starting:

- "Contact on WhatsApp" uses lucide's `MessageCircle`, as designed, not WhatsApp's mark: `layout.md`'s `WhatsAppButton` row changes.
- A wine without a photo shows lucide's `BottleWine`, as `catalogue.md` says ("a bottle"); the design's `Wine` (a glass) is to change in lume-designs.
- The first 8 cards' photos load eagerly: the first screen plus one more, two rows on a desktop and four on a phone; the rest lazily.

Found while building:

- A component may import only its own `components/` and `model/` (`eslint-plugin-boundaries`), not its feature's `messages/`, and reads only the page's language. The WhatsApp message is in the seller's main language, which may not be the page's once the language switch comes (LUME-246). So it's built at the feature's root, `catalogue/contact.ts`, which may import `messages/`, with `createTranslator`, and the page passes the link down. `layout.md` says so, for the wine's page and the cart's messages to follow.
- `listWines` answers the wines alone, not the API's cursor: nothing reads it until more wines load as the buyer scrolls (LUME-249).
- `WineCard` is a Client Component already, as `layout.md` says, since `MoreWines` will render it.
- No test yet shows the message in the seller's language on a page in the other one: until the language switch, a seller's page is always in their main language. The English seller's test checks the message follows the seller's language.

Agreed with the user during the review (a fresh reviewer, two rounds, every point settled):

- **A page's calls wait for the seller,** not in parallel as `rendering.md` said: the wines are asked in the page's language, and `app/i18n.ts` picks it from the seller. `rendering.md` now says so, and the page reads in that order, with no wines call for a missing seller.

From the review:

- `EmptyState` takes no action yet, and `ProductCard`'s `detail` is required (`string | null`): nothing passes the rest until the filters (LUME-248). `layout.md`'s row, which describes the whole milestone, keeps the action.
- `SellerLanguage` isn't exported from `shop`; `layout.md`'s `shop/` line names `whatsAppLink`.
- The English seller's test is named for what it checks: the message in the seller's language on a page in the other one waits for the language switch (LUME-246).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/11
<!-- SECTION:FINAL_SUMMARY:END -->
