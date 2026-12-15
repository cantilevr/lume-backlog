---
id: LUME-222
title: Security headers
status: Done
assignee: []
created_date: '2026-12-15T00:44:00Z'
updated_date: '2026-12-15T15:12:00Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-221
type: chore
project: lume-site
ordinal: 180000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `docs/conventions.md` (Headers: the Content-Security-Policy with `build.inlineStylesheets: 'never'`).

Checked with `wrangler pages dev`, and in production once lume-infra's "The site at lumeserve.com" has landed (a land with deliver off).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Every page sends the security headers lume-site's conventions name, its Content-Security-Policy included, and loads with no CSP violation
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From lume-site `docs/conventions.md` (Security headers) and `docs/patterns/testing.md` (end to end: every answer carries the security headers).

- `public/_headers`, Cloudflare Pages' own file, with one `/*` rule sending to every address:
  - `Content-Security-Policy: default-src 'none'; style-src 'self'; img-src 'self'; font-src 'self'; frame-ancestors 'none'; base-uri 'none'; form-action 'none'`
  - `Referrer-Policy: strict-origin-when-cross-origin`
  - `X-Content-Type-Options: nosniff`
  - `Permissions-Policy: camera=(), microphone=(), geolocation=(), payment=()`
- `astro.config.ts`: `build.inlineStylesheets: 'never'`, so every style, the Geist `@font-face` rules included, is a file under `/_astro/` that `style-src 'self'` allows. Today Astro inlines it, which the policy would block.
- e2e, against `wrangler pages dev` over the build, in Chromium and WebKit: for every page (`/pt/`, `/en/`) and an unknown address, the answer carries each header with its value; and every page loads with no CSP violation, caught by a `securitypolicyviolation` listener the test adds before the page loads (Playwright's init scripts aren't subject to the page's CSP), with the styles and the font checked to have actually applied, so a blocked stylesheet can't pass unnoticed.
- The production check, once lume-infra's "The site at lumeserve.com" has landed: `curl -sI https://lumeserve.com/pt/` shows the headers, and the page loads with no CSP violation in the browser's console.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Before this task Astro inlined the site's only stylesheet (2.3 kB, under its default threshold), which `style-src 'self'` would block; `build.inlineStylesheets: "never"` writes it to `/_astro/`.
- The CSP test catches a violation through a `securitypolicyviolation` listener added by `page.addInitScript`, which the page's CSP doesn't apply to. Checked that it fails both with the styles inlined (`style-src-elem inline`) and with `font-src 'none'`. It also waits for the stylesheet to apply (body's font is Geist) and for the fonts to load before reading the violations.
- Under `wrangler pages dev` the unknown address answers 404 with the headers; it's checked for the headers only, since the not-found page is its own task.
- `docs/patterns/testing.md`'s end-to-end row now also names the CSP check.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-site/pull/4
<!-- SECTION:FINAL_SUMMARY:END -->
