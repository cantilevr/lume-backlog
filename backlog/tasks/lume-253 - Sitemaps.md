---
id: LUME-253
title: Sitemaps
status: In Progress
assignee: []
created_date: '2026-12-15T00:45:28Z'
updated_date: '2026-12-16T18:39:00Z'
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
- [ ] #1 Each seller's sitemap lists the catalogue and every published wine, with alternates for two languages
- [ ] #2 `/sitemap.xml` lists every seller with a published wine, cached for an hour; robots.txt allows everything and names it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `patterns/search.md` (Indexed, Sitemaps), `patterns/layout.md` (`sitemap.xml/route.ts`, `robots.ts`, the catalogue feature holding the sitemaps), `patterns/rendering.md`, `conventions.md` (`SITE_URL`), and `lume-api`'s "List the sellers" use case.

- **The client:** `@cantilevr/lume-api-client` 4.15.0, which has `listSellers` (`GET /cellar/sellers`).
- **The API's calls, in `catalogue`'s `api/`:**
  - `list-sellers.ts`: the addresses of every seller with a published wine, paging `GET /cellar/sellers` 200 at a time until `next` is empty (a page can hold fewer, or none), up to 50,000. Each call is made with `next: { revalidate: 3600 }`, so Next.js's data cache keeps it for an hour.
  - `list-wine-ids.ts`: a seller's published wines' ids, paging `GET /cellar/sellers/{address}/wines` 200 at a time, with the address encoded as `listWines` does, up to 49,999 so the catalogue and its wines fit in 50,000 addresses. Uncached, as pages are. None when no seller has the address.
- **The XML, in `catalogue`'s `model/sitemap.ts`:** pure functions. `sellerSitemap(siteUrl, address, seller, wineIds)` returns a `<urlset>` with the catalogue and each wine. A seller with one language gets the plain address. A seller with two gets, for each entry, the main language's `?lang=` address, with `xhtml:link` alternates for `pt`, `en` and `x-default`, the same set as the page's own `hreflang`, taken from `shop`'s `alternatesOf`. `sitemapIndex(siteUrl, addresses)` returns a `<sitemapindex>` with one `/{address}/sitemap.xml` per seller. Both are absolute from `SITE_URL`.
- **The routes:**
  - `app/[address]/sitemap.xml/route.ts`: `getSeller`, or 404; then the wine ids, then the XML (`application/xml`). Not cached.
  - `app/sitemap.xml/route.ts`: `await connection()`, so it renders per request and isn't prerendered at build, where the API can't be reached; it's cached for an hour through its calls' data cache.
  - `app/robots.ts`: allows everything and names `${SITE_URL}/sitemap.xml`. It's dynamic so `SITE_URL` is read as it renders, not at build.
- **Tests:**
  - Vitest with MSW, calling each route's `GET`: the seller's sitemap for one language and for two, paging across `next`, a 404 for a missing seller, and the cap.
  - Vitest with MSW: the index across pages, including an empty page that has a `next`.
  - `robots.txt` in Vitest.
  - End to end against the API's image: a seeded seller's sitemap lists the catalogue and its published wine but not an unpublished one; the index lists the seller; `/robots.txt` names the index; and the index is still cached after a new seller publishes.
- **Docs:** `patterns/search.md` (Sitemaps: the data cache in place of `revalidate = 3600`; each entry's alternates `pt`, `en` and `x-default`; the index stops at 50,000 and the split isn't built), `patterns/layout.md` if the files differ, and `patterns/testing.md` for what the tests own.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user before building:
  - **The index's cache:** `revalidate = 3600` on the route makes Next.js 16.5 prerender `/sitemap.xml` at build time, which calls the API and fails the build (tried). So the route is dynamic, and each `GET /cellar/sellers` call is kept for an hour in the data cache.
  - **The alternates:** each entry names `pt`, `en` and `x-default`, itself included, as Google asks and as the page's `hreflang` does.
  - **The split:** not built. The index stops at 50,000 sellers, and a draft task is proposed for the split.
<!-- SECTION:NOTES:END -->
