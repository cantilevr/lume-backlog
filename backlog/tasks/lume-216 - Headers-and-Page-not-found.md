---
id: LUME-216
title: Headers and "Page not found"
status: In Progress
assignee: []
created_date: '2026-12-15T00:43:44Z'
updated_date: '2026-12-15T16:05:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-214
  - LUME-215
type: feature
project: lume-cellar
ordinal: 174000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from lume-cellar `docs/conventions.md` (Headers), `pages/not-found.md`, `patterns/rendering.md`. Designs: `#page-not-found`.

Until the language task, a page without a seller is in `Accept-Language`'s language.

Docs to update: doc-20, the buyers row: lume-cellar's logs hold no IP.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every answer carries a Content-Security-Policy with a nonce new on each request, and the Referrer-Policy, X-Content-Type-Options and Permissions-Policy that conventions.md names
- [ ] #2 `/`, and any address that isn't a catalogue, answers 404 "Page not found" with noindex, in `Accept-Language`'s language
- [ ] #3 "Page not found" has no `axe` violations
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/conventions.md` (Security headers), `docs/pages/not-found.md`, `docs/patterns/rendering.md` and `docs/patterns/layout.md`. Design: [#page-not-found](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#page-not-found).

- **`src/proxy.ts`** (Next.js 16's middleware): makes a nonce for each request (random bytes, base64) and builds the Content-Security-Policy from `conventions.md`'s table: `default-src 'self'`; `script-src 'self' 'nonce-…' 'strict-dynamic'`; `style-src 'self' 'nonce-…'`; `style-src-attr 'unsafe-inline'`; `img-src 'self'`; `connect-src 'self'`; `frame-ancestors 'none'`; `base-uri 'none'`; `form-action 'self'`. It sets the policy on the response, and passes it and the nonce to Next.js in the request's headers, so Next.js puts the nonce on its scripts. The matcher leaves out `/_next/static`, `/_next/image` and `/_health`. Under `next dev` only, `script-src` also gets `'unsafe-eval'`, which React's dev build needs (agreed). LUME-217 adds Sentry's ingest to `connect-src`, along with Sentry.
- The policy is built by a pure function in `platform/` and unit-tested in Vitest.
- **`next.config.ts`'s `headers()`**: `Referrer-Policy: strict-origin-when-cross-origin`, `X-Content-Type-Options: nosniff`, `Permissions-Policy: camera=(), microphone=(), geolocation=(), payment=()`, on every path.
- **"Page not found"**: `app/not-found.tsx` already answers `/` and any other address with a 404 in `Accept-Language`'s language. This adds `noindex`.
- **Tests** (agreed): Playwright, against the built app, checks the headers on a page and on `/_health`, that the nonce is new on each request and is on Next.js's scripts, that the 404 has `noindex` in both languages, and runs `axe` on "Page not found" with `@axe-core/playwright`. `patterns/testing.md` gains the rows for the headers and for where `axe` runs.
<!-- SECTION:PLAN:END -->
