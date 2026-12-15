---
id: LUME-217
title: The error page, logs and Sentry
status: Done
assignee: []
created_date: '2026-12-15T00:43:47Z'
updated_date: '2026-12-15T18:45:00Z'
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
- [x] #1 Each page request logs one JSON line (id, method, path, language), with no cookie and no IP; a failed request logs its error; the health path and Next.js's static files and images log none
- [x] #2 A failure shows the error page, with "Try again" and noindex, with no `axe` violations; its controls are 44px on touch and 36px with a mouse
- [x] #3 An error reaches Sentry with the environment, the release and the request's id, from the server and from the browser, with no IP
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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

Found while building:

- `lucide-react`'s newest version (1.92.0) was too new for pnpm's release-age wait, and `pnpm add` wrote an exemption for it into `pnpm-workspace.yaml`. That was reverted; 1.91.0 is installed instead.
- `@sentry/nextjs`'s `captureRequestError` puts every request header, cookies included, on the event. `onRequestError` calls `captureException` instead, with the tag `request_id` and the route as context.
- Sentry 11 has no `sendDefaultPii`: its replacement, `dataCollection`, collects user info, cookies and headers by default, so the server sent `user.ip_address` and the browser asked Sentry to infer the IP (`infer_ip: "auto"`). Both SDKs get `dataCollection: { userInfo: false, cookies: false, httpHeaders: false }`, type-checked with `satisfies`, so an option that doesn't exist fails the type check. The e2e tests check that nothing sent carries an IP or asks for one.
- Sentry's `Dedupe` drops an event identical to the one before it, so `/_fail` puts the request's id in its error's message, and each test failure is its own.
- On a server failure, Next.js answers 500 with a bare document (`<html id="__next_error__">`, no `lang`, no text), and the browser draws `error.tsx` from the RSC payload. So the error page needs JavaScript, unlike the docs' "each page works without JavaScript"; the docs now say so. `axe` runs on the drawn page.
- `global-error.tsx` has no request to read, so it uses the browser's languages, chosen as `Accept-Language` is. Its own messages come from `platform/i18n/messages.ts`, which `app/i18n.ts` now imports too.
- Next.js also writes its own non-JSON line on standard error for a failure, beside our JSON line.
- `error.tsx` and `global-error.tsx` share `app/error-message.tsx`.

From the review (a fresh reviewer, four rounds, every point settled):

- `SENTRY_DSN` is read once by each server bundle, and validated as Sentry reads a DSN (a key, and a project id last in its path). A malformed one no longer fails every request in the proxy: Sentry stays off, and `register` writes one error line.
- The browser's SDK loads lazily, only with a DSN and after the page, from `platform/observability/sentry-browser.ts`: the first load carries none of it (the lazy chunk is about 83 KB gzipped). It has an explicit list of integrations: errors only, no tracing, replay or sessions, since a session asked Sentry to keep the IP. Its chunk has no nonce and is trusted through `'strict-dynamic'`, so the nonce test now reads the scripts the server writes.
- The root layout's `NextIntlClientProvider` passes only the error page's three messages.
- The browser's `request_id` is the id of the request that loaded the document, and stays that one after a navigation inside the app. The user chose this; the docs say so.
- A Client Component that fails on the server and again in the browser sends two events: two failures, in two runtimes. The docs say so.
- The tests now prove the matcher keeps static files and images out of the proxy (`unstable_doesMiddlewareMatch`), and that "Try again" makes an RSC request without reloading.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/8
<!-- SECTION:FINAL_SUMMARY:END -->
