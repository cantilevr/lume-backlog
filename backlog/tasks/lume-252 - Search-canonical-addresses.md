---
id: LUME-252
title: 'Search: canonical addresses'
status: Done
assignee: []
created_date: '2026-12-15T00:45:26Z'
updated_date: '2026-12-16T18:35:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-250
type: feature
project: lume-cellar
ordinal: 210000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 8 of Cellar: Shared catalogue, Found and previewed.

Built from lume-cellar `patterns/search.md`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Each page's canonical address is its `?lang=` address, with `hreflang` alternates and `x-default` for a seller with two languages, and the plain address for one
- [x] #2 A filter or a cursor is never part of the canonical address
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `patterns/search.md` ("One address per page and language") and `conventions.md` (Running, `SITE_URL`):

- **The base:** the root layout's `generateMetadata` sets `metadataBase` from `SITE_URL`, read on the server when it renders, so every canonical and alternate address is absolute: `https://cellar.lumeserve.com/quinta-x?lang=pt`.
- **The addresses:** a pure function in `shop`'s model, `alternatesOf(seller, language, path)`, beside `sellerPath`, gives Next.js's `alternates` for a seller's page at `path`:
  - a seller with two languages: `canonical` is `path?lang=<the page's language>`, and `languages` names `pt` and `en` as `path?lang=pt` and `path?lang=en`, and `x-default` as the plain `path`;
  - a seller with one language: `canonical` is the plain `path`, with no alternates.
- **The pages:** the catalogue's and a wine's `generateMetadata` add `alternates: alternatesOf(seller, language, "/{address}")` and `"/{address}/{wine.id}"`. The path is built from the params alone, never the query, so a filter or a cursor (`?after=`) is never part of it. A catalogue's later page keeps its `noindex, follow`, and names the first page as canonical. A missing seller or wine stays `{}`.
- **Tests:** in the page tests (`test/app/catalogue.test.tsx`, `wine.test.tsx`), the `alternates` for a seller with one language and one with two, in each language, and for a catalogue with filters and `?after=`. In `e2e/language.spec.ts`, the `<link rel="canonical">` and `hreflang` links against the built app, absolute from `SITE_URL`, which `playwright.config.ts` gives as the app's own address.
- **Docs:** `patterns/search.md` says where the addresses are made (`alternatesOf`, `metadataBase`); `layout.md`'s root layout line names `metadataBase`; `testing.md`'s page tests own the canonical address and its alternates.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- A wine's canonical address is built from the id the API returns, not the one in the address: the proxy normalises only the seller's address, and an id typed in uppercase is a valid UUID that opens the same wine, so it would otherwise name itself as canonical. Found in review.
- `SITE_URL` is read by the root layout's `generateMetadata` as `metadataBase`; Next.js keeps a canonical relative without it, so the end-to-end test's absolute `href` proves it's applied. `playwright.config.ts` gives it as the app's own address.
- A catalogue's later page (`?after=`) names the first page as canonical, as AC #2 asks, and keeps its `noindex, follow`.
- The page docs (`pages/catalogue.md`, `pages/wine.md`) now state each page's canonical address.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/22
<!-- SECTION:FINAL_SUMMARY:END -->
