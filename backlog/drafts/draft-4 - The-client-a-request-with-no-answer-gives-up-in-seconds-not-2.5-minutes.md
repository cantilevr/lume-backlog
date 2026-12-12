---
id: DRAFT-4
title: 'The client: a request with no answer gives up in seconds, not 2.5 minutes'
status: Draft
assignee: []
created_date: '2026-12-12T13:18:53Z'
updated_date: '2026-12-12T13:18:55Z'
labels:
  - console
dependencies: []
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The generated client's fetch (`lume-api/clients/mutator/src/fetch.ts`) times out each attempt after 30 seconds (`timeoutMs: 3e4`). It retries a request that gets no answer, a 502, 503 or 504, or a command still in progress up to 4 times (`retries: 4`), waiting 0.25, 1, 2 and 4 seconds between attempts, with jitter. A request the API never answers therefore fails only after about 2.5 minutes (5 × 30 s plus up to 7 s of waits). Until then, Save, Publish or a photo keeps its spinner.

Since LUME-154, a wine's changes go one at a time (Console's `data.md`, Versions). A request that gets no answer now also holds the wine's next change for that long.

Found during LUME-154 (2026-12-12). The user finds 2.5 minutes far too long. What to decide:
- the timeout per attempt;
- how many retries, and whether writes (which carry an `Idempotency-Key`) get fewer than reads;
- whether the limit should be a total for all attempts rather than per attempt;
- whether these are the client's defaults for every app, or Console sets its own through `configure()` (`src/platform/api/configure-api.ts`).

If Console sets its own, that part is a second task, in lume-console.

Project: lume-api (`clients/mutator`).
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
