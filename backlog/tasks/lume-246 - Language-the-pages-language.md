---
id: LUME-246
title: 'Language: the page''s language'
status: Done
assignee: []
created_date: '2026-12-15T00:45:10Z'
updated_date: '2026-12-16T13:28:00Z'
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
- [x] #1 The language asked (`?lang=`, the `lume_lang` cookie, then `Accept-Language`) picks the page's among the seller's; `<html lang>` and the API's answers follow it; pages send `Vary: Accept-Language, Cookie`
- [x] #2 Pages without a seller (not found, the error page) are in the language asked
- [x] #3 `?lang=` for a language the seller lacks redirects 307 to the address without it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `patterns/language.md`, and from `patterns/layout.md` (the proxy, `<html lang>`), `patterns/rendering.md` (the seller's call in no language, the page's calls in its language) and `pages/not-found.md`.

- **The language asked**, in `platform/i18n/language.ts`: `?lang=pt|en` first (any other value is ignored), then the `lume_lang` cookie, then `Accept-Language`, as it already is, otherwise Portuguese. One function, given the three.
- **The proxy** works out the language asked and passes it to the page as `x-lume-language`. It also passes the request's path and query as a new `x-lume-url`, so the shop's layout can read `?lang=`, since a layout gets no `searchParams` and no path (agreed; `layout.md` gains the header). It overwrites both headers when the request already carries them, as it does `x-lume-address`. The log line's `language` is that same language asked, as `conventions.md` says.
- **`app/i18n.ts`** reads `x-lume-language`. On a seller's page, the page's language is the language asked when the seller has it, and the seller's main one otherwise. With no seller, or no answer, it is the language asked. `<html lang>` follows through `getLocale()`, as it already does. The catalogue's and the wine's calls already send `Accept-Language` from `getLocale()`, so they follow it too; the seller's own call is still asked in no language.
- **The 307**: the shop's layout reads `?lang=` from `x-lume-url`. When it names a language the seller doesn't have, the layout redirects with `redirect()` (307) to the same path and query without `lang`. A value that isn't `pt` or `en` is ignored and doesn't redirect.
- **`Vary`**: dropped, as agreed. Next.js 16 overwrites a page's `Vary` (see the notes), and pages are `private, no-store`. `language.md` now says so.
- **Not found and the error page** are in the language asked, since `i18n.ts` falls back to it with no seller or no answer. That now includes `?lang=` and the cookie.
- **Tests**:
  - `language.test.ts`: the order of the three sources.
  - `proxy.test.ts`: the headers it passes, a forged one overwritten, the log line's language.
  - Page tests (Vitest, MSW): `<html lang>` and the API's `Accept-Language` per source; a one-language seller ignores the language asked; the 307 and its `location`; no redirect for a language the seller has, or for an unknown value; the not-found pages and the error page's words in the language asked.
  - `e2e/language.spec.ts`, with the seed fixture's new `changeLanguages`: the page's language on the built app, the 307, and the pages without a seller.
- **Docs**: `layout.md` (the proxy's `x-lume-url`), `language.md` (`Vary`), `testing.md` (what page, proxy and e2e tests own; the fixture's languages).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **`Vary` can't be sent on pages.** Next.js 16's page renderer calls `res.setHeader('Vary', 'rsc, next-router-state-tree, …')` (`next/dist/build/templates/app-page-runtime.js:482`). That replaces whatever the proxy, or `next.config`'s `headers()`, set. I checked both on the built app: `/_health` keeps the proxy's `Vary`, but pages lose it. With the user, it was dropped: pages are `Cache-Control: private, no-store`, so no cache stores them, and `language.md` says so. **AC #1's `Vary` part is superseded; the task's criterion needs updating.**
- **`x-lume-url`** (agreed) carries the path and query, because a layout gets no `searchParams`. `languageInUrl` splits on `?` rather than parsing a URL. A `//host` path never reaches the layout, since Next.js answers repeated slashes with a 308 first. Next.js also strips `_rsc` before the proxy sees the URL, so it never ends up in a redirect.
- **Page language.** `pageLanguageOf(seller, asked)` is in `shop`'s model. A two-language seller's pages used to always be in the main language; now they are in the language asked. The WhatsApp messages (`contact.ts`, `ask.ts`) stay in the seller's main language, and tests now check that on a page in the other language.
- **`global-error.tsx`** keeps the browser's languages alone (`pages/not-found.md`), through `languageAccepted`.
- **Page tests** set the proxy's headers (`x-lume-language`, `x-lume-url`) rather than `Accept-Language`. The order `?lang=`, cookie, `Accept-Language` is the proxy's and is tested there. `testing.md`'s rows were updated to match. This was my call, flagged here.
- **Interim, until LUME-247:** a buyer who reaches `/quinta-x?lang=en`, with a Portuguese browser and no cookie, then clicks a wine, gets a Portuguese wine page. Links don't carry `?lang=` yet. On a client navigation, the kept layout (header, footer) can stay English.
- The e2e seed fixture gained `changeLanguages` (`PUT /accounts/{id}/languages`).
- In review: three tests were made to check the page's language against the seller's main one (`ask.ts`, the footer, the wine's formats), and `testing.md`'s rows were renamed.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/15
<!-- SECTION:FINAL_SUMMARY:END -->
