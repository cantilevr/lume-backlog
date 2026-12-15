---
id: LUME-236
title: 'A seller''s pages: not found, failures, case'
status: Done
assignee: []
created_date: '2026-12-15T00:44:43Z'
updated_date: '2026-12-15T19:50:00Z'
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
- [x] #1 An unknown address, or a seller with Cellar off, answers 404 "This catalogue doesn't exist" with noindex, with no `axe` violations
- [x] #2 No answer from the API within 10 seconds, a 5xx or a 429 shows the error page
- [x] #3 An address in another case redirects 308 to its lowercase form
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-236, lume-cellar `docs/pages/not-found.md`, `docs/patterns/rendering.md` (the API's answers as pages, the timeout), `docs/patterns/layout.md` (where a 404 lands), `docs/patterns/search.md` (an address in another case), `docs/patterns/language.md` (pages without a seller), `docs/patterns/testing.md`, the `#catalogue-not-found` and `#error` designs (lume-designs `src/cellar/Pages.tsx`, `Missing`), lume-api's `get-seller.md` (an unknown address, an invalid one and Cellar off are all 404 `cellar.seller.not_found`), and the client's `lumeFetch`.

- **A missing seller:** `shop`'s `getSeller` answers `undefined` for 404 `cellar.seller.not_found`, and throws on anything else. The shop's layout calls `notFound()` without a seller; `app/i18n.ts` uses the language asked.
- **`app/[address]/not-found.tsx`:** thin; renders `shop`'s `CatalogueNotFound`: `PageMessage` with `SearchX`, "This catalogue doesn't exist", "Check the link you were sent.", no header or language switch. Its title is the heading, through `ui/`'s `PageHead` (see the notes); `noindex` is Next.js's own for a 404. `catalogueNotFound` and `checkLink` go in `shop`'s messages.
- **Failures:** a 5xx, a 429, or no answer is thrown from the layout, so `error.tsx` shows the error page with Next.js's 500. `platform/api/` sets the client's `callTimeoutMs` to 10 seconds itself, as `rendering.md` does, rather than relying on the client's default.
- **The case:** the proxy, seeing an address-shaped first segment with capitals, redirects 308 to the same path and query with that segment in lowercase.
- **Tests:** Vitest page tests with MSW: the 404 for `cellar.seller.not_found` and its language; the layout throwing on a 500, a 429 and an API that doesn't answer within 10 seconds (fake timers). Proxy tests: the 308, its query kept, nothing for an address already in lowercase. Playwright: a local API stub, `e2e/api-stub.ts`, given as `LUME_API_URL`, answers 404 `cellar.seller.not_found` to every seller; `/quinta-x` answers 404 "This catalogue doesn't exist", `noindex`, in the language asked, with no `axe` violations.
- **Docs:** `patterns/testing.md` (the API stub, the timeout's test), `pages/not-found.md`, `patterns/layout.md` and `patterns/rendering.md` (`PageHead`, `platform/api/`'s timeout, the not-found pages' JavaScript).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Agreed with the user before starting:

- The catalogue's not-found page is checked with `axe` in Playwright against the built app, through a local API stub, `e2e/api-stub.ts` (like `sentry-collector.ts`), given as `LUME_API_URL`, until LUME-239 brings the API's image.

Agreed with the user while building:

- Next.js ignores `generateMetadata` on a not-found page below the root (its bundled docs, `file-conventions/not-found.md`, Metadata), so `[address]/not-found.tsx` had no `<title>`, and axe flagged `document-title`. The page renders its `<title>` through `ui/`'s `PageHead`, which gains a `noindex` option: off there, as Next.js already adds `noindex` to a 404, on for the error page. `pages/not-found.md` and `layout.md`'s `PageHead` row say so; the wine's not-found (LUME-242) does the same.

Found while building:

- lume-api answers 404 `cellar.seller.not_found` for an unknown address, an invalid one and Cellar off alike (`get-seller.md`), so one refusal covers criterion #1. `getSeller` answers `undefined` for it, and throws anything else; `app/i18n.ts` then uses the language asked, and the layout throws again, for the error page.
- The client's `configure` replaces every setting not given with its default, so the tests' `configure` would have hidden `platform/api/`'s own timeout. `platform/api/client.ts` exports its settings, `apiSettings`; `test/api.ts` spreads them, and the timeout's test runs with the client's retries, as on the server: a 5-second attempt, a retry, the 10-second deadline. With 20 seconds set, the test fails.
- A 503 (like 502 and 504) reaches the layout as `client.api.unreachable`, after the client's retries; a 500 and a 429 are thrown at once. A 429 from a rate limiter in front of the API may have no problem body (it's then `client.api.unexpected`); the tests' 429 and 503 have none.
- The redirect lowercases only the address segment, keeps the rest of the path and the query, and is logged as any request. `/_Fail` and `/Favicon.ico` aren't address-shaped and aren't redirected.

Agreed with the user during the review (a fresh reviewer, two rounds, every point settled):

- **The catalogue's not-found page needs JavaScript.** A `notFound()` thrown while the page renders, from the layout or the page alike, makes Next.js answer 404 with its bare error document (`<html id="__next_error__">`, the `noindex` meta only), and the browser draws the page from the RSC payload; only an address no route matches, `app/not-found.tsx`, is drawn on the server. This is Next.js's path for a 404 decided before streaming. It's documented as a second exception next to the error page, in `layout.md`, `pages/not-found.md` and `rendering.md`, and applies to the wine's not-found (LUME-242) too. Playwright checks the 404 and `noindex` with JavaScript off.
- **The timeout stays pinned** at 10 seconds in `platform/api/`, though it's the client's default, so a change to that default can't change it; the comment says so.

From the review:

- The unit test's "no seller's header" check was dropped: it rendered the not-found page alone, so it couldn't fail. The e2e test, which goes through the routing, keeps it.
- `rendering.md`'s table and its paragraph on JavaScript name both not-found pages.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/10
<!-- SECTION:FINAL_SUMMARY:END -->
