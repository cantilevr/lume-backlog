---
id: LUME-195
title: 'clients: a call with no answer gives up after 10 seconds'
status: To Do
assignee: []
created_date: '2026-12-12T13:18:53Z'
updated_date: '2026-12-13T17:06:44Z'
labels:
  - console
dependencies: []
type: bug
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The generated client's fetch (lume-api `clients/mutator/src/fetch.ts`) times out each attempt after 30 seconds and retries a request that gets no answer, a 502, 503 or 504, or a command still in progress up to 4 times, waiting 0.25, 1, 2 and 4 seconds between attempts, with jitter; the call as a whole has no limit (`docs/modules/platform/web/openapi.md`). A request the API never answers therefore fails only after about 2.5 minutes, and until then Save, Publish or Remove keeps its spinner. Since LUME-154 a wine's changes go one at a time, so it also holds the wine's next change for that long.

Decided with the user (2026-12-13):
- Each attempt times out after 5 seconds, and the call as a whole after 10. The API's slowest foreground work is an R2 call, capped at 8 s, after which it answers 503 itself; an email is sent after the answer, through an event. A write abandoned at 5 s is retried with the same `Idempotency-Key`, so it finds its command in progress and waits for it within the total.
- Reads and writes alike: writes are idempotent by their key.
- These are the client's defaults, for every app; Console doesn't set its own, and takes them with the new client version through Renovate.
- Uploads aren't affected: Console sends a file straight to storage with its own `fetch` (`upload-to-storage.ts`).

Docs to update in lume-api: `docs/modules/platform/web/openapi.md` (the timeout and retry lines).

Found during LUME-154 (2026-12-12).

Built from: lume-api `clients/mutator/src/fetch.ts`, `docs/modules/platform/web/openapi.md`

Integration branch: bug/api-fixes
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A call the API never answers fails with client.api.unreachable after at most 10 seconds, for reads and writes alike
- [ ] #2 An attempt with no answer is abandoned after 5 seconds and retried with the same Idempotency-Key while time is left
- [ ] #3 A call that gets a 503 is still retried with backoff, and succeeds when a retry gets an answer within the 10 seconds
- [ ] #4 Cancelling a call through its signal still stops it at once
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
