---
id: LUME-235
title: 'The seller''s pages: header and footer'
status: In Progress
assignee: []
created_date: '2026-12-15T00:44:40Z'
updated_date: '2026-12-15T19:09:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-217
  - LUME-227
  - LUME-233
type: feature
project: lume-cellar
ordinal: 193000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Shared catalogue, A seller's catalogue opens.

Built from lume-cellar `patterns/layout.md` (header, footer, its links to `https://lumeserve.com/pt/` or `/en/` and `/pt/privacy` or `/en/privacy`), `patterns/rendering.md`, `pages/catalogue.md`. Designs: `#catalogue`, `#catalogue-no-logo`.

Installs the client at the version with "cellar: get a seller". Until the language task, pages are in the seller's main language.

Docs to update: doc-4, "Where it's used": lume-cellar's row.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A seller's address shows the header, with their logo or initials and name, and the footer: "Made with lume", "Privacy" and the notice on minors, linking lumeserve.com
- [ ] #2 Pages are in the seller's main language and send `Cache-Control: private, no-store`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-235, lume-cellar `docs/patterns/layout.md` (the tree, a feature's parts, the header and the footer, Text on every page), `docs/patterns/rendering.md`, `docs/patterns/language.md`, `docs/patterns/testing.md`, `docs/pages/catalogue.md`, the `#catalogue` and `#catalogue-no-logo` designs (lume-designs `src/cellar/Pages.tsx`, `Frame`), Console's `initialsOf`, lume-api's `get-seller.md` and Next.js 16.5's bundled docs (caching headers).

- **Client:** `@cantilevr/lume-api-client` 4.12.0, the version with "cellar: get a seller" (LUME-233). `platform/api/` configures it once with `LUME_API_URL` (its 10-second call timeout is the docs'), and gives each call `Accept-Language` and `cache: "no-store"`.
- **`features/shop/`:** `model/` holds `Seller` (name, logo, initials, languages, main language); `api/get-seller.ts` calls `GET /cellar/sellers/{address}` in the seller's main language, shared by the request through React's `cache`; `components/` holds `SellerHeader` and `SellerFooter`; `messages/` holds the footer's words (`madeWith`, `privacy`, `minors`) under `shop`.
- **`app/[address]/(shop)/layout.tsx`:** loads the seller and renders the header, the page and the footer; `page.tsx` is the catalogue's place, empty until LUME-237. A missing seller and the API's failures are LUME-236's.
- **The page's language:** the proxy passes the address (the path's first segment) as `x-lume-address`; `app/i18n.ts` loads that seller through the same cached call and uses their main language, and the language asked without a seller or without an answer. `<html lang>` follows. The language asked, `x-lume-language` and the switch are LUME-246's.
- **`ui/`:** `SiteHeader` and `SiteFooter`, as in the design; `SellerMark`, the logo through `next/image` (since the CSP's `img-src` is `'self'`), or the initials, rendered on the server so it works without JavaScript; `next.config`'s `images.remotePatterns` names `files.lumeserve.com`.
- **Footer links:** `https://lumeserve.com/{pt|en}/` and `https://lumeserve.com/{pt|en}/privacy`, in the page's language.
- **Cache-Control:** Next.js's own header for a dynamic page, `private, no-cache, no-store, max-age=0, must-revalidate`, which holds both `private` and `no-store`.
- **Tests:** Vitest page tests with MSW answering as the API (Testing Library, jsdom): the header with a logo, with initials, the footer and its links in Portuguese and English, the language from the seller's main one, and the API asked in it. Checked in production: a seller's address sends `Cache-Control` with `private` and `no-store`.
- **Docs:** `patterns/layout.md` (the `ui/` table gains `SellerMark`; `platform/api/`), `patterns/testing.md` if the page tests' setup needs saying.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Agreed with the user before starting:

- Pages keep Next.js's own `Cache-Control` for a dynamic page, which holds `private` and `no-store`, rather than replacing it with exactly `private, no-store`.
- Until LUME-239 brings the API into CI, Playwright can't render a seller's page; the header is checked in production instead, and the rest in Vitest page tests.
- The logo is a server-rendered `ui/` component through `next/image`, not shadcn's Avatar, which shows the image only once JavaScript runs; `files.lumeserve.com` goes into `remotePatterns` now rather than in LUME-237.
<!-- SECTION:NOTES:END -->
