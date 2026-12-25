---
id: LUME-365
title: 'lume-cellar: /health and /fail, with no underscore'
status: Done
assignee: []
created_date: '2026-12-23T03:01:25Z'
updated_date: '2026-12-25T19:09:00Z'
labels:
  - cellar
dependencies:
  - LUME-364
type: chore
project: lume-cellar
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The health path and the failure path drop their leading underscore: `src/app/%5Fhealth/` becomes `src/app/health/`, and `src/app/%5Ffail/` becomes `src/app/fail/`. Next.js keeps a folder starting with `_` out of routing, so today the underscore is written as `%5F`. The paths no longer need the underscore to stay clear of a catalogue: `health` and `fail` are reserved addresses (LUME-364).

What else moves with them: `platform/observability/request.ts`'s unlogged path, the Playwright `webServer` url, the proxy and address unit tests, `test/app/fail.test.ts`, and the end-to-end specs (`error`, `sentry`, `language`, `headers`, `page`).

Integration branch: chore/plain-health-and-fail-paths

The release records the new image on lume-infra's branch of the same name, where the probes move with it (LUME-366), so production never probes a path its image doesn't serve.

Docs to update: lume-cellar `docs/conventions.md` (the health path, now a reserved address rather than an underscore, and `LUME_TEST_FAILURES`), `docs/patterns/layout.md`, `docs/patterns/testing.md`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 /health answers 200 with no body, and writes no log line
- [x] #2 /fail fails on purpose when LUME_TEST_FAILURES is 1, and is a 404 otherwise
- [x] #3 /_health and /_fail are no longer served
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `docs/conventions.md` (Running), `patterns/layout.md` and `patterns/testing.md`:

- `src/app/%5Fhealth/` becomes `src/app/health/`, and `src/app/%5Ffail/` becomes `src/app/fail/`; what they do doesn't change.
- `platform/observability/request.ts` leaves `/health` out of the log, and Playwright's `webServer` waits on it.
- The unit and end-to-end tests move to the new paths. The proxy and address tests that used `/_fail` as a path that isn't shaped as an address use `/_next`, which still exists.
- `e2e/page.spec.ts` checks `/health`'s empty body, and that `/_health` and `/_fail` are 404s.
- The three docs name the new paths, and say they're reserved addresses rather than ones no seller's address could take.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `fail` is shaped as an address, as `_fail` wasn't, so the proxy passes it as `x-lume-address` and `app/i18n.ts` asks the API for that seller, once. There is none, so the page is in the language asked, as for any unknown address. `/health` is a route handler that never loads `i18n.ts`, so it still calls nothing.
- `/_health` and `/_fail` now reach `[address]`, whose seller isn't found: "This catalogue doesn't exist", a 404.
- LUME-364 (cantilevr/lume-api#153) must be in production before this lands: until then a seller could claim `health` or `fail`, and their catalogue would be hidden.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/47
<!-- SECTION:FINAL_SUMMARY:END -->
