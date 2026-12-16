---
id: LUME-247
title: 'Language: the switch'
status: Done
assignee: []
created_date: '2026-12-15T00:45:12Z'
updated_date: '2026-12-16T13:59:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-246
type: feature
project: lume-cellar
ordinal: 205000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Shared catalogue, In the buyer's language.

Built from lume-cellar `patterns/language.md`, `patterns/layout.md` (the header). Designs: `#catalogue`, `#catalogue-one-language`, `#shop-wine-one-language`.

This task closes the slice. Check, in production: a two-language seller switches to English.

Docs to update: doc-4, "Where it's used": lume-cellar's row.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 With two languages, PT and EN show in the header, and a choice is kept for 6 months; with one, there's no switch
- [x] #2 Links carry `?lang=` when the page isn't in the seller's main language
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `patterns/language.md` (the switch, links carrying `?lang=`), `patterns/layout.md` (the header) and the designs `#catalogue`, `#catalogue-one-language`, `#shop-wine-one-language`.

- **The proxy keeps the choice.** A request with `choose=1` is answered with a 307 to the same address without `choose`. When its `?lang=` is `pt` or `en`, the same response sets `lume_lang` to it: `Path=/`, `Max-Age` 180 days, `HttpOnly`, `Secure`, `SameSite=Lax`. With no `?lang=`, or one naming neither, it only strips `choose` and sets no cookie. This happens before the address's normal form is checked, so `/Quinta-X?lang=en&choose=1` is stripped first and then normalised. A pure helper in `platform/i18n` (beside `languageInUrl`) reads the choice from the URL. The proxy builds the response.
- **The switch.** For a seller with two languages, `shop`'s `SellerHeader` renders `LanguageChoice`, a Client Component that reads the browser's address (`usePathname` and `useSearchParams`). It renders `PT` and `EN` through a new `ui/` component, `LanguageSwitch`: a `<nav>` labelled "Idioma"/"Language", with two plain `<a rel="nofollow">` links, each to the same address with `lang=<language>&choose=1` and the rest of the query kept. `aria-current` marks the page's language. `SiteHeader` places it on the right. It uses plain `<a>`, not `next/link`, because a prefetch would go through the proxy and set the cookie unasked, and because a full load is what changes `<html lang>`. Each link is `--control-height` high, so it's 44px on touch. A seller with one language gets no switch.
- **Links carry `?lang=`.** `shop`'s model gains a helper that builds a path within a seller's pages, adding `?lang=<page's language>` when that isn't the seller's main language. Three links use it: `WineCard`'s link to a wine, the wine page's "All wines", and the wine not-found page's "See the catalogue". The not-found page loads the seller through the shared `getSeller` to know its main language.
- **Words:** `shop.language` ("Idioma" / "Language").
- **Tests.** Vitest covers the proxy (the redirect, the cookie's attributes, `choose` without a valid `?lang=`), the helpers, the shop layout (the switch with two languages, none with one, the hrefs with the query kept, `aria-current`), and the catalogue and wine pages (links with and without `?lang=`). In `e2e/language.spec.ts`, Playwright covers a two-language seller switched to EN: the page is English, the cookie is kept, and a page opened afterwards without `?lang=` is still English; and a one-language seller shows no switch.
- **Docs.** `patterns/language.md` gets the cookie's attributes and the `choose` case. `patterns/layout.md` gets the `ui/` table's `LanguageSwitch`. `pages/catalogue.md`, `pages/wine.md` and `pages/not-found.md` get the links. `patterns/testing.md` gets what the tests now own.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: the cookie's attributes are `Path=/`, 180 days, `HttpOnly`, `Secure`, `SameSite=Lax`. `choose=1` without a valid `?lang=` redirects without `choose` and sets no cookie. Both are now in `patterns/language.md`.
- Agreed with the user: the wine's not-found page keeps the seller's whole header, switch included. `pages/not-found.md` said every not-found page has no switch. The wine's renders under the shop layout, which can't know its page threw `notFound()`, so the doc now says it has one.
- `choose=1` is handled right after the log line, before the address's normal form. A `/Quinta-X?lang=en&choose=1` takes two redirects, `choose` first, which only a typed or forged link can reach.
- Review: the header is the layout's, which Next.js keeps on client navigation. Built from the request's `x-lume-url`, the switch pointed at the page the buyer came from after a card or "All wines" click. It now reads the browser's address in `LanguageChoice`. The server renders it too, so it still works without JavaScript. `choiceUrl` moved to `platform/i18n/language.ts`, so the API client's schemas stay out of the browser bundle. The e2e test checks the switch after the card click.
- Review: dropped the fallbacks for states that can't happen. The wine's not-found narrows with a single `if (!seller) notFound()`.
- `WineCard` now takes its `href` instead of the seller's address, so the catalogue builds it with `sellerPath`.
- The end-to-end suite runs `pnpm start` on the last build: run `pnpm build` before `pnpm e2e` locally.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/18
<!-- SECTION:FINAL_SUMMARY:END -->
