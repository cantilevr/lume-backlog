---
id: LUME-246
title: 'Language: the page''s language'
status: In Progress
assignee: []
created_date: '2026-12-15T00:45:10Z'
updated_date: '2026-12-16T13:12:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-241
type: feature
project: lume-cellar
ordinal: 204000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Shared catalogue, In the buyer's language.

Built from lume-cellar `patterns/language.md`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The language asked (`?lang=`, the `lume_lang` cookie, then `Accept-Language`) picks the page's among the seller's; `<html lang>` and the API's answers follow it; pages send `Vary: Accept-Language, Cookie`
- [ ] #2 Pages without a seller (not found, the error page) are in the language asked
- [ ] #3 `?lang=` for a language the seller lacks redirects 307 to the address without it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `patterns/language.md`, and from `patterns/layout.md` (the proxy, `<html lang>`), `patterns/rendering.md` (the seller's call in no language, the page's calls in its language) and `pages/not-found.md`.

- **The language asked**, in `platform/i18n/language.ts`: `?lang=pt|en` first (any other value is ignored), then the `lume_lang` cookie, then `Accept-Language`, as it already is, otherwise Portuguese. One function, given the three.
- **The proxy** works out the language asked and passes it to the page as `x-lume-language`. It also passes the request's path and query as a new `x-lume-url`, so the shop's layout can read `?lang=`, since a layout gets no `searchParams` and no path (agreed; `layout.md` gains the header). It overwrites both headers when the request already carries them, as it does `x-lume-address`. The log line's `language` is that same language asked, as `conventions.md` says.
- **`app/i18n.ts`** reads `x-lume-language`. On a seller's page, the page's language is the language asked when the seller has it, and the seller's main one otherwise. With no seller, or no answer, it is the language asked. `<html lang>` follows through `getLocale()`, as it already does. The catalogue's and the wine's calls already send `Accept-Language` from `getLocale()`, so they follow it too; the seller's own call is still asked in no language.
- **The 307**: the shop's layout reads `?lang=` from `x-lume-url`. When it names a language the seller doesn't have, the layout redirects with `redirect()` (307) to the same path and query without `lang`. A value that isn't `pt` or `en` is ignored and doesn't redirect.
- **`Vary: Accept-Language, Cookie`**: the proxy sets it on the responses it lets through. Next.js appends its own `Vary` values (`rsc`, …) to it, which the e2e test checks on the built app.
- **Not found and the error page** are in the language asked, since `i18n.ts` falls back to it with no seller or no answer. That now includes `?lang=` and the cookie.
- **Tests**:
  - `language.test.ts`: the order of the three sources.
  - `proxy.test.ts`: the headers it passes, a forged one overwritten, the log line's language, `Vary`.
  - Page tests (Vitest, MSW): `<html lang>` and the API's `Accept-Language` per source; a one-language seller ignores the language asked; the 307 and its `location`; no redirect for a language the seller has, or for an unknown value; the not-found pages and the error page's words in the language asked.
  - `e2e/headers.spec.ts`: `Vary` on the built app.
- **Docs**: `layout.md` (the proxy's `x-lume-url`), and `testing.md` if the page tests' request helper changes.
<!-- SECTION:PLAN:END -->
