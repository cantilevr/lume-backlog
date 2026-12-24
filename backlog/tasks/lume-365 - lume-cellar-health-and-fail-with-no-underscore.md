---
id: LUME-365
title: 'lume-cellar: /health and /fail, with no underscore'
status: To Do
assignee: []
created_date: '2026-12-23T03:01:25Z'
updated_date: '2026-12-24T01:52:07Z'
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
- [ ] #1 /health answers 200 with no body, and writes no log line
- [ ] #2 /fail fails on purpose when LUME_TEST_FAILURES is 1, and is a 404 otherwise
- [ ] #3 /_health and /_fail are no longer served
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
