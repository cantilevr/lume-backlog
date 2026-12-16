---
id: LUME-253
title: Sitemaps
status: Done
assignee: []
created_date: '2026-12-15T00:45:28Z'
updated_date: '2026-12-16T18:48:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-251
  - LUME-252
type: feature
project: lume-cellar
ordinal: 211000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 8 of Cellar: Shared catalogue, Found and previewed.

Built from lume-cellar `patterns/search.md` (sitemaps, robots.txt).

Bumps the client to the version with "cellar: list the sellers".

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Each seller's sitemap lists the catalogue and every published wine, with alternates for two languages
- [x] #2 `/sitemap.xml` lists every seller with a published wine, cached for an hour; robots.txt allows everything and names it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `patterns/search.md` (Indexed, Sitemaps), `patterns/layout.md` (`sitemap.xml/route.ts`, `robots.ts`, the catalogue feature holding the sitemaps), `patterns/rendering.md`, `conventions.md` (`SITE_URL`), and `lume-api`'s "List the sellers" use case.

- **The client:** `@cantilevr/lume-api-client` 4.15.0, which has `listSellers` (`GET /cellar/sellers`).
- **The API's calls, in `catalogue`'s `api/`:**
  - `list-sellers.ts`: the addresses of every seller with a published wine, paging `GET /cellar/sellers` 200 at a time until `next` is empty (a page can hold fewer, or none), up to 50,000. Each call is made with `next: { revalidate: 3600 }`, so Next.js's data cache keeps it for an hour.
  - `list-wine-ids.ts`: a seller's published wines' ids, paging `GET /cellar/sellers/{address}/wines` 200 at a time, with the address encoded, up to 49,999, so the catalogue and its wines fit in 50,000 addresses. Uncached, as pages are.
- **The XML, in `catalogue`'s `model/sitemap.ts`:** pure functions.
  - `sellerSitemap` returns a `<urlset>` with the catalogue and each wine. A seller with one language gets the plain address. A seller with two gets, for each entry, the main language's `?lang=` address, with `xhtml:link` alternates for `pt`, `en` and `x-default`, taken from `shop`'s `alternatesOf`.
  - `sitemapIndex` returns a `<sitemapindex>` with one `/{address}/sitemap.xml` per seller.
  - Both are absolute from `SITE_URL`.
- **The routes:**
  - `app/[address]/sitemap.xml/route.ts`: `getSeller`, or 404; then the wine ids, then the XML (`application/xml`).
  - `app/sitemap.xml/route.ts`: cached through its calls' data cache.
  - `app/robots.ts`: allows everything and names `${SITE_URL}/sitemap.xml`.
  - All three render on request, never at build: `connection()` in the two sitemaps, and `dynamic = 'force-dynamic'` in `robots.ts`.
- **Docs:** `patterns/search.md` (Sitemaps), `patterns/testing.md`, `patterns/layout.md` (`platform/api/`) and `conventions.md` (`.next/cache`, one replica).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Agreed with the user before building:**
  - **The index's cache:** `revalidate = 3600` on the route makes Next.js 16.5 prerender `/sitemap.xml` at build time, which calls the API and fails the build (tried). So the route is dynamic, and each `GET /cellar/sellers` call is kept for an hour in the data cache, on the pod's disk.
  - **The alternates:** each entry names `pt`, `en` and `x-default`, itself included, as Google asks and as the page's `hreflang` does.
  - **The split:** not built. The index stops at 50,000 sellers. A draft task for the split is worth proposing.
- **Found while building:**
  - The seller's sitemap needs `connection()` too: without it, Next.js tries to prerender `/[address]/sitemap.xml` at build. The client wraps Next.js's "dynamic usage" signal as `client.api.unreachable`, so the build fails.
  - `robots.ts` is static by default, so it would read `SITE_URL` at build; it's `force-dynamic`.
  - The data cache is wiped by `pnpm build`. Playwright's `webServer` clears `fetch-cache` before `pnpm start`, so each run's index starts empty.
- **From review:**
  - A seller that disappears between `getSeller` and the wines call answers 500, not 404: guarding that race wasn't worth the code.
  - The docs that said nothing is cached now name the index's calls.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/23
<!-- SECTION:FINAL_SUMMARY:END -->
