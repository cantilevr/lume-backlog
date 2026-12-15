---
id: LUME-223
title: The list of services
status: Done
assignee: []
created_date: '2026-12-15T00:44:02Z'
updated_date: '2026-12-15T16:04:00Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-221
  - LUME-257
  - LUME-258
type: feature
project: lume-site
ordinal: 181000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `pages/services.md`, `patterns/texts.md`. Designs: `#site-services`.

It lists only the services that receive personal data today: Hetzner, Cloudflare (Email Routing included), Resend, Grafana Cloud, Sentry, and Google, for the mailbox the contact forwards to. Each later milestone adds its own (Import adds OpenRouter).

Docs to update: doc-20, "Before the first customer": the list of services is done, at its addresses.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `/pt/services` and `/en/services` list each service that receives personal data today: what it receives and where, in each language
- [x] #2 Each language's page has no `axe` violations
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/services.md`, `docs/patterns/texts.md`, `layout.md`, `language.md`, `testing.md`, and the designs `#site-services` and `#site-services-phone` (lume-designs `src/site/Pages.tsx`).

Agreed with the user before building:
- **Header now, footer later.** This task adds `SiteHeader` with `LanguageLinks`. `SiteFooter` comes with the home page (LUME-227), once all four texts exist and the provider is known.
- **Three columns, as designed:** Service, Receives, Where. `docs/pages/services.md` follows.
- **The head, the sitemap and `robots.txt`**, as `language.md` describes them.
- **Borders come from LUME-258's `--default-border-width`**, in lume-tokens' new minor version.

Steps:
1. **Tokens:** take the lume-tokens release that carries `--default-border-width`.
2. **The `legal` collection:** `src/content.config.ts` loads `src/content/legal/{pt,en}/*.md` with the schema `title`, `description`, `updated`. `src/content/legal/{pt,en}/services.md` hold the introduction and the table, with the rows from doc-20's "Services that receive personal data", limited to the services that receive personal data today: Hetzner, Cloudflare (Email Routing included), Resend, Grafana Cloud, Sentry, and Google for the contact's mailbox.
3. **Pages:** `src/pages/{pt,en}/[text].astro` take one page per entry of the collection in their language, and refuse a text missing in the other language.
4. **`LegalText` layout:** the title; "Last updated {date}" through `Intl.DateTimeFormat`; in English, the note that the Portuguese text prevails; then the body. The body's styles are scoped to the layout and take every value from the tokens. A table sits in a wrapper that scrolls sideways within itself and is focusable, so it's reachable by keyboard and `axe` passes on a phone.
5. **`Page` layout:** takes the description and writes the canonical address and the `pt`/`en` hreflang alternates; the `x-default` is `/` for the home and the Portuguese address for a text. It renders `SiteHeader`.
6. **Components:** `SiteHeader` ("lume", linking to the home in the page's language) and `LanguageLinks` ("PT · EN": the page's language as text, the other as a link to the same page, `hreflang` set).
7. **i18n:** `src/i18n/pt.ts` and `en.ts`, checked against each other by the type check, with the keys this task uses.
8. **Search engines:** `@astrojs/sitemap` with both languages as alternates, the not-found page left out; `public/robots.txt` allows everything and names `/sitemap-index.xml`.
9. **Tests (Playwright):** both services pages open in their language and list each service with what it receives and where; an `axe` check on every page in each language (`@axe-core/playwright`); every link reaches a page that answers 200; the language links reach the same page; the security headers and no CSP violation on the new pages; on a phone the table scrolls within itself and the page doesn't; the head carries the canonical address and the alternates.
10. **Docs:** `pages/services.md`, `patterns/layout.md`, `patterns/testing.md` and `README.md` follow the code.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Markdown processor:** Astro 7's default Markdown processor, Sätteri, runs no rehype plugins. The site takes `unified()` from `@astrojs/markdown-remark`, which `texts.md`'s remark plugin for the provider needs too. `conventions.md` says so.
- **Addresses:** `build.format: 'preserve'` builds a text as `pt/services.html`, which Pages serves at `/pt/services`, and keeps a home as `pt/index.html`, at `/pt/`. `Astro.url.pathname` then carries `.html`, so `restOf()` strips it. The sitemap would write a home as `/pt`, so its `serialize` adds the slash.
- **A text missing in one language:** `texts.md` said the type check refuses it, but `astro check` can't see which entries exist. `src/content/legal.ts` refuses it at build time instead, along with a different `updated` in each language. `texts.md` now says so. **This departs from the doc and is for the user to confirm.**
- **The table on a phone:** its cells wrap, so at 320–375px it fits the column. It scrolls sideways within its own focusable box only when it's still wider, as the design's own table does. The phone test checks the box scrolls by itself and the page never overflows. The `services.md` phone state says so.
- **The translation note** is a site word, `translation`, written by `LegalText` (`TextHeading`), as the design draws it under the date. It isn't repeated in each English Markdown file.
- **The table's head** is semibold: lume-tokens has no medium weight, which the design's shadcn table uses. Cells are aligned middle and the head is 40px tall, as the design's.
- **Language links:** the page's language is text, per `layout.md`. The design draws both as links with `aria-current`, but the doc settles it.
- **The homes' `axe` check** waits for the home page task (LUME-227): today they're the "lume" placeholder with no `h1` (`page-has-heading-one`). The `axe` check covers both services pages, on a phone and a desktop.
- **The services' rows** are doc-20's "Services that receive personal data", limited to today's services. Import's private bucket for sellers' files is left out of Cloudflare's row until Import brings it. The text is for the user to review.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-site/pull/6
<!-- SECTION:FINAL_SUMMARY:END -->
