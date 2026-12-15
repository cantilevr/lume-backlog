---
id: LUME-217
title: The error page, logs and Sentry
status: To Do
assignee: []
created_date: '2026-12-15T00:43:47Z'
updated_date: '2026-12-15T18:13:31Z'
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
