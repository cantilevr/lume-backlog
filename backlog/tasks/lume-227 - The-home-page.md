---
id: LUME-227
title: The home page
status: Done
assignee: []
created_date: '2026-12-15T00:44:19Z'
updated_date: '2026-12-15T18:44:00Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-219
  - LUME-222
  - LUME-224
  - LUME-226
  - LUME-225
type: feature
project: lume-site
ordinal: 185000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `pages/home.md`, `pages/not-found.md`, `patterns/language.md` (`/` redirecting 302 by `Accept-Language` through `functions/index.ts`, with `Vary` and `no-store`). Designs: `#site-home`, `#site-not-found`.

Docs to update: doc-20, "Before the first customer": the texts are linked from lumeserve.com.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `/pt/` and `/en/` show what lume is, the contact address, and links to the four texts
- [x] #2 `/` redirects 302 to `/en/` for a browser that prefers English, and to `/pt/` otherwise
- [x] #3 Any other address answers 404, in both languages, and no page has `axe` violations
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/home.md`, `docs/pages/not-found.md`, `docs/patterns/language.md`, `layout.md`, `testing.md`, `conventions.md`, and the designs `#site-home`, `#site-home-en`, `#site-home-phone` and `#site-not-found`.

1. **The redirect:** `functions/index.ts`, a Pages Function on `/` only. It picks the language from `Accept-Language`: the highest `q` that's Portuguese or English in any region, ties in order, `q=0` refused, otherwise Portuguese. It answers 302 to `/pt/` or `/en/` with `Vary: Accept-Language` and `Cache-Control: private, no-store`. The choice is a plain function, tested by Vitest in `test/` for the cases `testing.md` lists.
2. **The footer:** `SiteFooter`, on every page in its language: the four texts and "Contact: {email}" as a `mailto:` link, styled as designed. The list of texts lives in one place, `i18n`, read by the footer and the home.
3. **The home:** `/pt/` and `/en/` show the title "lume", `homeLead`, `homeCellar`, `homeContact` with the address as a `mailto:` link, then "Legal" and the four texts. They're made of new components, and the description is `homeLead`.
4. **Not found:** `src/pages/404.astro`, in both languages, each block with its own `lang`, each with its heading and a link to its home. Its header is "lume" alone, linking to `/`. No language links, no footer, `noindex`, `<html lang="pt-PT">`. `Page` takes an optional language for it.
5. **Tests (Playwright):**
   - `/` redirects as `Accept-Language` asks, with `Vary` and `no-store`.
   - Each home shows its words, the contact and the four texts.
   - An unknown address answers 404 with both languages and their links.
   - `axe` checks the homes and the not-found page on a phone and a desktop.
   - The footer's links are covered by the every-link check.
6. **Docs:**
   - `layout.md`: the footer without the provider's name, and `SiteFooter` built.
   - `testing.md`: the homes' `axe` check is no longer deferred, and the redirect is the one answer without the security headers.
   - `conventions.md`: the redirect's headers.
   - The page docs follow anything that changes.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Agreed with the user:**
  - The footer drops the provider's name, as designed; the texts already name the provider.
  - The not-found page is `<html lang="pt-PT">`, each block carries its own `lang`, and its "lume" links to `/`.
  - Cloudflare doesn't apply `_headers` to a Function's answer (checked under `wrangler pages dev`). So the 302 from `/` carries no security headers, and the docs say so rather than repeating the headers in the Function.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-site/pull/10
<!-- SECTION:FINAL_SUMMARY:END -->
