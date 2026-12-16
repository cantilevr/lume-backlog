---
id: LUME-241
title: 'A wine: the page'
status: Done
assignee: []
created_date: '2026-12-15T00:44:56Z'
updated_date: '2026-12-16T12:51:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-239
  - LUME-240
type: feature
project: lume-cellar
ordinal: 199000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4 of Cellar: Shared catalogue, A wine's page.

Built from lume-cellar `pages/wine.md`. Designs: `#shop-wine`, `#shop-wine-no-photo`, `#shop-wine-no-notes`, `#shop-wine-no-whatsapp`.

Bumps the client to the version with "cellar: get a seller's wine". "All wines" links back; the title is "{producer} {name} {vintage} · {seller}", with no "NV" when there's no vintage. No Add until the Cart milestone.

Docs to update: doc-4, "Where it's used": lume-cellar's row.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A card opens its wine: photo, title, the facts (region, grapes and vintage, each when set, and alcohol, formatted in the page's language), the notes, each format with its price, "Prices include VAT.", and the sheet's link
- [x] #2 "Ask on WhatsApp" opens a message about the wine, in the seller's language; without WhatsApp it isn't there
- [x] #3 The wine's page has no `axe` violations
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-241, lume-cellar `docs/pages/wine.md`, `pages/catalogue.md` (a card opens the wine), `patterns/layout.md`, `rendering.md`, `language.md` (formats), `testing.md`, the designs `#shop-wine`, `#shop-wine-no-photo`, `#shop-wine-no-notes`, `#shop-wine-no-whatsapp` (lume-designs `src/cellar/Pages.tsx`, `WinePage`), and the client's `getSellerWine` (4.14.0).

- **The client:** `@cantilevr/lume-api-client` 4.14.0, with `getSellerWine`.
- **The `wine` feature:**
  - `model/wine.ts`: the wine as its page shows it (producer, name, vintage, region, grapes, alcohol, notes, photo, sheet, and its formats: label, units, volume, price).
  - `api/get-wine.ts`: `getSellerWine` in the page's language, address and id encoded, shared by the page and its metadata through React's `cache`. `cellar.wine.not_found` and `cellar.seller.not_found` answer none, so the page calls `notFound()`; the not-found page itself, and the 404 for an id that isn't a UUID, are LUME-242's.
  - `ask.ts`: "Ask on WhatsApp"'s link, built at the feature's root as `catalogue`'s `contact.ts` is: the message in the seller's main language, `{wine}` being the producer, name and vintage (agreed), none without WhatsApp.
  - `components/`: `WinePage` (back link, `Gallery`, producer and title, `FactList`, notes, `OfferRow`s, "Prices include VAT.", the sheet's link, `WhatsAppButton`), `OfferRow` (label and size, "Case of {units} x {size}", the price; no stepper or Add until Cart).
  - `messages/`: the page's words in both languages, gathered in `app/i18n.ts`.
- **Formats:** money, sizes and alcohol through `Intl.NumberFormat` in the page's language (`pt-PT`, `en-GB`), in `platform/i18n/`.
- **`ui/`:** `Gallery` (`next/image`, sized for the column; a bottle without a photo), `FactList`, `OfferRow`'s row, `TextLink` for the back and sheet links; `ProductCard` takes an `href`, so a card opens its wine.
- **The route:** `app/[address]/(shop)/[wineId]/page.tsx`, with `generateMetadata`: "{producer} {name} {vintage} · {seller}", no "NV".
- **Tests:** a page's test for each criterion's states (everything, no photo, no notes or sheet, no WhatsApp, the facts formatted in each language, the title, the API asked in the page's language, a failure thrown); the catalogue's test for the card's link; an end-to-end `axe` check on a seeded wine's page (#3).
- **Docs:** `pages/wine.md` (the `region` key, `{wine}`'s content), `patterns/layout.md` for the new `ui/` parts.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Agreed with the user:**
  - `{wine}` in "Ask on WhatsApp"'s message is the producer, the name and the vintage when there is one, as the title has them.
  - `rendering.md`'s "a card's at most 480px, a wine's at most 1080px" didn't match the code: Next.js's default sizes go up to 3840, and that gap predates this task. The user chose to reword the doc, not to cap the sizes in the config. Each photo is now as wide as the layout draws it, at the screen's density, through its `sizes`.
- **`region`:** `wine.md`'s text table had no key for it, though the criterion and the design show it. Added: "Region" / "Região", as in the design.
- **The title waits for the seller,** as the page does. CI's first run showed `generateMetadata`, reading both at once, sent the wine's call for an address no seller has, and logged the API's `request.malformed` for an id that isn't a UUID.
- **`/quinta-x/a-wine` now matches the wine's route.** A missing seller there lands on the catalogue's not-found page, as `not-found.md` says. The stray-path test in `e2e/not-found.spec.ts` now uses `/quinta-x/a-wine/more`, which still matches no route.
- **Until LUME-242:**
  - An unpublished wine's `notFound()` lands in `[address]/not-found.tsx`.
  - An id that isn't a UUID reaches the API, which refuses it, so the page answers 500.
- **Formats:** `Intl` gives "18,50 €" with a no-break space, which keeps the amount and the € together.
- **Page tests:** `test/app/request.tsx` now holds the request mocks the catalogue's and the wine's tests share, and loads `i18n.ts` lazily, since `i18n.ts` imports the mocks.
- **Notes** keep their line breaks (`whitespace-pre-line`).
- **Review:** a reviewer with a fresh context checked the PR and raised six points:
  - the photo's width against `rendering.md` (taken to the user, who chose the doc);
  - the title's call order (fixed);
  - a test that sent an id that isn't a UUID to the API (fixed);
  - `titleOf` duplicated (kept: each feature owns its model);
  - an end-to-end test opening a wine from the catalogue (LUME-242's criterion #3);
  - the bottle's size (now the design's).

  All six are settled.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/13
<!-- SECTION:FINAL_SUMMARY:END -->
