---
id: LUME-217
title: The error page, logs and Sentry
status: In Progress
assignee: []
created_date: '2026-12-15T00:43:47Z'
updated_date: '2026-12-15T18:21:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-216
  - LUME-259
type: feature
project: lume-cellar
ordinal: 175000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from lume-cellar `docs/conventions.md` (Running: the log line from the proxy, `{ time, level, id, method, path, language }`, the id being CF-Ray; failures logged from `instrumentation.ts`'s `onRequestError`; the browser's DSN passed by the root layout to `SentryInit`), `pages/not-found.md` (the error page). Designs: `#error`.

The log line has no status: Next.js's proxy can't see the response's.

This task closes the slice. Check, in production: `https://cellar.lumeserve.com/` answers 404 with the headers, and its log line shows in Grafana.

Docs to update: doc-5, lume-cellar's logs go to Grafana and its errors to Sentry.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Each page request logs one JSON line (id, method, path, language), with no cookie and no IP; a failed request logs its error; the health path and Next.js's static files and images log none
- [ ] #2 A failure shows the error page, with "Try again" and noindex, with no `axe` violations; its controls are 44px on touch and 36px with a mouse
- [ ] #3 An error reaches Sentry with the environment, the release and the request's id, from the server and from the browser, with no IP
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From lume-cellar `docs/conventions.md` (Tools, Running), `docs/patterns/layout.md`, `docs/patterns/rendering.md`, `docs/patterns/testing.md`, `docs/pages/not-found.md`, the `#error` design (lume-designs `src/cellar/Pages.tsx`, `Missing`), Next.js 16.5's bundled docs (`error.js`, `instrumentation.js`), and doc-6 (Using another repo's change within a milestone).

- **Dependencies:** lume-tokens 0.4.0 (LUME-259: `--control-height` is 44px under `(pointer: coarse)`, with no JavaScript), `@sentry/nextjs` (without `withSentryConfig`: no source maps, no build token), `lucide-react` for the error page's icon, as Console.
- **Log line, proxy:** the request's id is `CF-Ray`, or a new UUID without it, always overwriting `x-request-id` on the request passed to the page. One JSON line on stdout, `{ time, level: "info", id, method, path, language }`: the path without its query, the language asked (`languageAsked`), and no cookie, IP or header. `/_health` logs nothing; `/_next/static` and `/_next/image` already skip the proxy. The CSP's `connect-src` adds the DSN's origin when there's one.
- **`src/instrumentation.ts`:** `register` starts Sentry on Node when `SENTRY_DSN` is set, with `environment`, `release` (`SENTRY_RELEASE`) and `sendDefaultPii: false`. `onRequestError` writes `{ time, level: "error", id, method, path, error }` and sends the error to Sentry with the tag `request_id` from `x-request-id`. Lint lets it import `platform/`, as `proxy.ts` does.
- **`platform/observability/`:** the log line, the request's id, Sentry's server settings, and `SentryInit`, a Client Component that starts the browser's Sentry from props (DSN, environment, release) and tags `request_id`.
- **Root layout:** reads the settings and `x-request-id` on the server and renders `SentryInit`, and wraps the page in `NextIntlClientProvider`, so `error.tsx` gets its words.
- **`app/error.tsx`:** `PageMessage` with the `CircleAlert` icon, "Something went wrong", "Try again in a moment." and a "Try again" button calling `retry()`; `<title>` is its heading, `noindex`. It sends to Sentry only an error thrown in the browser (no `digest`); a server failure was already sent by `onRequestError`. `app/global-error.tsx` shows the same in its own `Document`.
- **`ui/`:** shadcn's `Button`, at `min-h-(--control-height)` as in Console; `PageMessage` gets an optional icon, description and action; a component for the page's `<title>` and `noindex`, since `app/` writes no HTML elements.
- **`/_fail`, for the tests:** a page that throws on the server, or with `?in=browser` in the browser, only when `LUME_TEST_FAILURES=1`, which only Playwright sets; otherwise a 404.
- **Tests:** Vitest for the log line (id, path, language, no cookie, nothing for `/_health`), `onRequestError`'s line, and the CSP's Sentry origin. Playwright against the built app, with `/_fail`: the error page's 500, text in both languages, title, `noindex`, `axe`, "Try again", and the button at 36px with a mouse and 44px on touch. Sentry is checked through a local collector given as the DSN: the server's and the browser's events carry the environment, the release and `request_id`, with no IP and no cookie.
- **Docs:** `conventions.md` (Tools, Rules lint enforces, Running), `patterns/layout.md`, `patterns/testing.md`, `pages/not-found.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Agreed with the user before starting:

- Failures for the tests come from an env-gated route, `/_fail`, a 404 unless Playwright's `LUME_TEST_FAILURES=1` is set; Sentry is checked against a local fake DSN.
- `error.tsx` sends only errors thrown in the browser; `onRequestError` sends server failures, so each failure is one event.
- `@sentry/nextjs`, without its build wrapper.
- "Try again" calls `retry()`, not a full reload.
- The 44px on touch comes from lume-tokens (LUME-259, 0.4.0), installed here as doc-6 says, since Renovate watches only `main`.
<!-- SECTION:NOTES:END -->
