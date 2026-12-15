---
id: LUME-236
title: 'A seller''s pages: not found, failures, case'
status: In Progress
assignee: []
created_date: '2026-12-15T00:44:43Z'
updated_date: '2026-12-15T19:35:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-235
type: feature
project: lume-cellar
ordinal: 194000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Shared catalogue, A seller's catalogue opens.

Built from lume-cellar `pages/not-found.md`, `patterns/rendering.md` (the API's timeout and failures). Designs: `#catalogue-not-found`, `#error`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An unknown address, or a seller with Cellar off, answers 404 "This catalogue doesn't exist" with noindex, with no `axe` violations
- [ ] #2 No answer from the API within 10 seconds, a 5xx or a 429 shows the error page
- [ ] #3 An address in another case redirects 308 to its lowercase form
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-236, lume-cellar `docs/pages/not-found.md`, `docs/patterns/rendering.md` (the API's answers as pages, the timeout), `docs/patterns/layout.md` (where a 404 lands), `docs/patterns/search.md` (an address in another case), `docs/patterns/language.md` (pages without a seller), `docs/patterns/testing.md`, the `#catalogue-not-found` and `#error` designs (lume-designs `src/cellar/Pages.tsx`, `Missing`), lume-api's `get-seller.md` (an unknown address, an invalid one and Cellar off are all 404 `cellar.seller.not_found`), and the client's `lumeFetch`.

- **A missing seller:** `shop`'s `getSeller` answers `undefined` for 404 `cellar.seller.not_found`, and throws on anything else. The shop's layout calls `notFound()` without a seller; `app/i18n.ts` uses the language asked.
- **`app/[address]/not-found.tsx`:** thin; renders `shop`'s `CatalogueNotFound`: `PageMessage` with `SearchX`, "This catalogue doesn't exist", "Check the link you were sent.", no header or language switch. Its `generateMetadata` sets the title to the heading; `noindex` is Next.js's own for a 404. `catalogueNotFound` and `checkLink` go in `shop`'s messages.
- **Failures:** a 5xx, a 429, or no answer is thrown from the layout, so `error.tsx` shows the error page with Next.js's 500. `platform/api/` sets the client's `callTimeoutMs` to 10 seconds itself, as `rendering.md` does, rather than relying on the client's default.
- **The case:** the proxy, seeing an address-shaped first segment with capitals, redirects 308 to the same path and query with that segment in lowercase.
- **Tests:** Vitest page tests with MSW: the 404 for `cellar.seller.not_found` and its language; the layout throwing on a 500, a 429 and an API that doesn't answer within 10 seconds (fake timers). Proxy tests: the 308, its query kept, nothing for an address already in lowercase. Playwright: a local API stub, `e2e/api-stub.ts`, given as `LUME_API_URL`, answers 404 `cellar.seller.not_found` to every seller; `/quinta-x` answers 404 "This catalogue doesn't exist", `noindex`, in the language asked, with no `axe` violations.
- **Docs:** `patterns/testing.md` (the API stub), `patterns/layout.md` if the tree changes.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Agreed with the user before starting:

- The catalogue's not-found page is checked with `axe` in Playwright against the built app, through a local API stub, `e2e/api-stub.ts` (like `sentry-collector.ts`), given as `LUME_API_URL`, until LUME-239 brings the API's image.
<!-- SECTION:NOTES:END -->
