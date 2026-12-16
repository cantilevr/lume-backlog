---
id: LUME-242
title: 'A wine: not found'
status: Done
assignee: []
created_date: '2026-12-15T00:44:59Z'
updated_date: '2026-12-16T13:09:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-241
type: feature
project: lume-cellar
ordinal: 200000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4 of Cellar: Shared catalogue, A wine's page.

Built from lume-cellar `pages/wine.md` (gone), `pages/not-found.md`. Designs: `#shop-wine-gone`.

This task closes the slice. Check, in production: a wine opens from the catalogue, and an unpublished one answers 404.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A wine no longer published answers 404 "This wine is no longer in the catalogue." under the seller's header, with "See the catalogue" and noindex
- [x] #2 A wineId that isn't a UUID answers 404 without calling the API
- [x] #3 An end-to-end test opens a wine from the catalogue, and an unpublished one answers 404
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `pages/wine.md` (No longer published), `pages/not-found.md` and `patterns/layout.md` (Where a 404 lands); design `#shop-wine-gone`.

- **The UUID check** goes in `wine`'s `get-wine.ts`: a `wineId` the API's own schema (`schemas.GetSellerWineParams`'s `wineId`) refuses is no wine, answered without a call. The page and its title both read through `getWine`, so neither calls the API.
- **`[wineId]/not-found.tsx`**, thin, renders `wine`'s new `WineNotFound`: lucide's `Wine` icon, "This wine is no longer in the catalogue." and "See the catalogue", a link to `/{address}`, as the design draws it. It sits under `(shop)/layout.tsx`, so it's under the seller's header, in the seller's language. Not-found pages take no params, so the route reads the address from the proxy's `x-lume-address` header. The `<title>` is its heading, through `PageHead`, without its own `noindex`, which Next.js's 404 already adds.
- **`ui/`**: `PageMessage` owns its own `<main>` and fills the screen, so it can't go inside `ShopPage`'s `<main>`. Its message part is split out for use inside a page, and a link styled as a button is added for "See the catalogue". The `ui/` table in `layout.md` gets updated to match.
- **Tests**: a page test (Vitest, MSW) for the not-found's words, link and title in both languages, and for a non-UUID id answering 404 with no API call. In Playwright, an end-to-end test opens a wine from the seeded catalogue, unpublishes it, and checks the 404, its words, the header and `noindex`. axe checks the gone page too.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Until now a gone wine fell through to `[address]/not-found.tsx`, "This catalogue doesn't exist": `[wineId]/not-found.tsx` didn't exist.
- The UUID rule is the API client's own zod schema, `schemas.GetSellerWineParams.shape.wineId`, checked in `getWine`. The page and `generateMetadata` both read through it, so neither calls the API for a non-UUID id.
- `PageMessage` is now `<main>` + `ui/`'s new `Message`. `Message` is used inside `ShopPage`'s own `<main>`, so mains aren't nested. `ButtonLink` is new: `next/link` with the outline button's classes. `layout.md`'s `ui/` table lists both.
- Not-found pages get no params, so the route reads the address from the proxy's `x-lume-address`. The proxy sets it on every path whose first segment is shaped as an address, and a seller's wine always is one. `layout.md` says so.
- The e2e fixture gained `unpublishWine` (`DELETE …/published?version=`). `testing.md` says so.
- In review, `wineId` stopped being encoded: after the UUID check it can only hold hex digits and dashes. One point is left for its own task: the proxy's `x-lume-address` is missing for a hand-made percent-encoded address (`/casa%2Dferreira/…`) that Next.js decodes into a real seller, which breaks the page's language and, here, "See the catalogue"'s link. The fix is a 308 to the address's normal form, as for capitals.
- The e2e tests couldn't run locally (no `PACKAGES_READ_TOKEN` here). They ran in CI, where both new tests passed.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/14
<!-- SECTION:FINAL_SUMMARY:END -->
