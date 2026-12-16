---
id: LUME-260
title: A percent-encoded address redirects to its normal form
status: Done
assignee: []
created_date: '2026-12-16T13:07:41Z'
updated_date: '2026-12-16T13:41:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-242
type: bug
project: lume-cellar
ordinal: 200500
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The proxy reads a seller's address from the path as typed, while Next.js decodes it into `params`. So a percent-encoded address, such as `/casa%2Dferreira/<wineId>`, loads the seller but gets no `x-lume-address` header: the page comes out in the language asked, not the seller's (lume-cellar `patterns/language.md`), and a wine's not-found page links "See the catalogue" to `/null`. Found in review of LUME-242.

Each page has one address, as the proxy already ensures for an address in another case (`/Quinta-X` redirects 308 to `/quinta-x`); an encoded one joins that rule.

Built from lume-cellar `patterns/layout.md` (the proxy), `patterns/language.md`, `patterns/search.md` (canonical forms), `pages/not-found.md`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 An address with percent-encoded characters redirects 308 to its decoded form, keeping the rest of the path and the query: `/casa%2Dferreira/x?lang=en` goes to `/casa-ferreira/x?lang=en`
- [x] #2 An address with both capitals and encoding reaches its normal form in one redirect: `/Casa%2DFerreira` goes to `/casa-ferreira`
- [x] #3 A first segment whose encoding is not valid, such as `/%E0`, answers 404 "Page not found", not a 500
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The proxy reads the address from the raw path, while Next.js decodes `params`. The proxy will
decode the first segment before it takes it as an address. That makes "one address per page" cover
encoding as well as case.

- `platform/i18n/address.ts`: `addressOf(pathname)` decodes the first segment with
  `decodeURIComponent`, then trims and lowercases it. If the result is shaped as an address (the API
  client's pattern), it returns the segment as typed together with its normal form. If the encoding
  isn't valid, it says so. It still returns nothing for `/`, `/_fail`, `/favicon.ico` and `/..%2Fadmin`.
- `proxy.ts`:
  - A segment whose normal form differs from the segment as typed redirects 308 to the normal form,
    keeping the rest of the path and the query. This replaces `lowercased()`: one redirect for
    `/Casa%2DFerreira` and for `/%20Quinta-X`. Trimming stops a redirect loop on `/%20quinta-x`.
  - A first segment whose encoding isn't valid (`/%E0`) is rewritten to `/`, which has no page, so
    `app/not-found.tsx` answers "Page not found", 404, in the language asked. It goes out with the
    proxy's usual request headers (CSP nonce, request id, language) and no `x-lume-address`.
    Without this, Next.js answers its own 400 "Bad Request".
- Tests in `test/proxy.test.ts`:
  - The 308 for an encoded address, with the rest of the path and the query.
  - One redirect for capitals with encoding, and for spaces.
  - No redirect for a segment already normal.
  - `/%E0` rewritten to `/` with the headers set.
- The 404 page itself, its status and title, is checked by a test against the built app in
  `e2e/not-found.spec.ts`, since what it checks is Next.js's routing of the rewrite.
- Docs:
  - `patterns/search.md`: "An address typed in another case" becomes "an address typed in another
    case, encoded, or with spaces around it", and it says an encoding that isn't valid answers
    "Page not found".
  - `patterns/layout.md`: the proxy's line names the address's normal form.
  - `pages/not-found.md`: an address that can't be decoded is among "any other address".
  - `patterns/testing.md`: the proxy's row names the address's redirect and rewrite.

Agreed with the user:
- The rewrite target for a bad encoding is `/`, pinned by a test.
- The normal form is decoded, trimmed and lowercased.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- On `next dev` (16.5.1) before the change: `/%E0` gives 400 "Bad Request", Next.js's own pages-router
  document, after the proxy has run. A rewrite to `/_not-found`, Next.js's internal route, gives a
  500. A rewrite to a path no route matches gives `app/not-found.tsx` with a 404.
- `addressOf` now returns the segment as typed and its normal form, or `undecodable`. The proxy sets
  `x-lume-address` to the normal form. The redirect replaces `lowercased()`.
- `/%5Ffail` decodes to `_fail`, which isn't shaped as an address, so it isn't redirected. As before,
  only addresses get a normal form.
- From review: the address's pattern is checked on the decoded segment, before it's trimmed and
  lowercased. Otherwise a segment that's no address would get a seller's: `/%E2%84%AAasa-x`, a Kelvin
  sign that `toLowerCase()` makes `k`, and `/quinta-x%0A`, whose newline `trim()` removes. The
  pattern only allows spaces around an address, so trimming removes nothing else.
- End-to-end: the whole suite passes locally against the API's image and the built app (42 tests).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/16
<!-- SECTION:FINAL_SUMMARY:END -->
