---
id: LUME-216
title: Headers and "Page not found"
status: Done
assignee: []
created_date: '2026-12-15T00:43:44Z'
updated_date: '2026-12-15T18:00:00Z'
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
- [x] #1 Every answer carries a Content-Security-Policy with a nonce new on each request, and the Referrer-Policy, X-Content-Type-Options and Permissions-Policy that conventions.md names
- [x] #2 `/`, and any address that isn't a catalogue, answers 404 "Page not found" with noindex, in `Accept-Language`'s language
- [x] #3 "Page not found" has no `axe` violations
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/conventions.md` (Security headers), `docs/pages/not-found.md`, `docs/patterns/rendering.md` and `docs/patterns/layout.md`. Design: [#page-not-found](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#page-not-found).

- **`src/proxy.ts`** (Next.js 16's middleware): makes a nonce for each request (16 random bytes, base64) and builds the Content-Security-Policy from `conventions.md`'s table. It sets the policy on the response, and passes it to Next.js in the request's headers, so Next.js puts the nonce on its scripts. It runs on every path except `/_next/static` and `/_next/image`. Under `next dev` only, `script-src` also gets `'unsafe-eval'`, and `style-src` is `'self' 'unsafe-inline'` with no nonce, since Next.js's dev overlay writes `<style>` without one (both agreed). LUME-217 adds Sentry's ingest to `connect-src`, along with Sentry.
- The policy is built by `platform/security/`'s `contentSecurityPolicy`, unit-tested in Vitest.
- **`next.config.ts`'s `headers()`**: `Referrer-Policy`, `X-Content-Type-Options`, `Permissions-Policy`, on every path.
- **"Page not found"** (`app/not-found.tsx`, from LUME-208) answers `/` and any other address with a 404 in `Accept-Language`'s language. Next.js adds `noindex` to every 404 by itself. This adds the `<title>`, which is the heading (agreed).
- **Tests** (agreed): Playwright against the built app; `axe` through `@axe-core/playwright`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Lint boundaries:** `src/proxy.ts` and `src/instrumentation.ts` have to be at `src/`'s root, which boundaries refused. They're a boundaries *file* category, `entry` (v7's file descriptors; element `mode: "file"` is deprecated), and may import only `platform/`. Any other file at the root is still refused. `conventions.md`'s table says so.
- **noindex:** Next.js 16 injects `<meta name="robots" content="noindex">` on every 404, so `not-found.tsx` sets nothing; the e2e test checks it.
- **Title:** `axe` found no `<title>` (`document-title`). `not-found.tsx`'s `generateMetadata` sets it from `pageNotFound`. Next.js 16 streams metadata, so the `<title>` comes after `<head>` in the HTML; browsers, with or without JavaScript, read it.
- **Lint:** only `src/proxy.ts` is allowed at `src/`'s root for now; the Sentry task adds `instrumentation.ts`.
- **AGENTS.md:** `next dev` writes and keeps current an `AGENTS.md` for agents (read the installed Next.js's bundled docs; heed its upgrade reminders). As agreed, it's committed and `CLAUDE.md` imports it (`@AGENTS.md`), so Next.js's updates to it reach every session. `CLAUDE.md` adds that an upgrade reminder is told to the user, not acted on inside a task, since upgrades come from Renovate. `conventions.md` records it.
- **Review:** a fresh reviewer raised 8 points; all are settled. Fixed: the dev overlay's styles, a check on the `<title>`, the not-found doc scoped to the not-found pages, lint narrowed to the proxy, `page.spec.ts` trimmed. Kept: the empty first commit (the task process needs it; the squash removes it), and no CSP on `/_next/static` and `/_next/image` (confirmed).
- **The proxy on `/_health`:** the CSP is on every answer, as AC #1 says, `/_health` included. Next.js's static files and images are left out: a policy governs documents, not scripts or images (as Next.js's CSP guide does).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/7
<!-- SECTION:FINAL_SUMMARY:END -->
