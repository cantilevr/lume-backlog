---
id: LUME-195
title: 'clients: a call with no answer gives up after 10 seconds'
status: Done
assignee: []
created_date: '2026-12-12T13:18:53Z'
updated_date: '2026-12-13T17:54:00Z'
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
- [x] #1 A call the API never answers fails with client.api.unreachable after at most 10 seconds, for reads and writes alike
- [x] #2 An attempt with no answer is abandoned after 5 seconds and retried with the same Idempotency-Key while time is left
- [x] #3 A call that gets a 503 is still retried with backoff, and succeeds when a retry gets an answer within the 10 seconds
- [x] #4 Cancelling a call through its signal still stops it at once
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
In `clients/mutator/src/fetch.ts`:

- Settings: `timeoutMs` becomes `attemptTimeoutMs`, default 5 000 (was 30 000), and a new `callTimeoutMs`, default 10 000, limits the call as a whole. No app sets `timeoutMs` today (Console sets `baseUrl` and `retries`, lume-cli `baseUrl` and `headers`), so the rename breaks nothing.
- `lumeFetch` makes one deadline signal for the call. Each attempt is aborted by the caller's signal, its own attempt timeout, or the deadline, whichever comes first; each wait between retries is cut off by the caller's signal or the deadline.
- When the deadline fires, the call throws the last attempt's error: `client.api.unreachable` for no answer or a 502/503/504, or the 409 in-progress refusal if that was the last answer. A retry still runs while time is left, its attempt cut to what remains.
- A cancel through the caller's signal still throws its reason at once, during an attempt or a wait.
- The retries, their waits and the reused `Idempotency-Key` are unchanged.

Tests in `clients/test/mutator.test.ts`, with fake timers: one per criterion below, and the existing timeout tests moved to the new settings.

Docs: `docs/modules/platform/web/openapi.md`, the setup row and the retry lines (the two timeouts and the deadline).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Decided with the user (2026-12-13): both limits are settings, `attemptTimeoutMs` and `callTimeoutMs`; `timeoutMs` goes. When the 10 s run out during a wait, the call fails at the deadline with the last attempt's error, not early.
- The timeouts are `setTimeout`-backed `AbortController`s, cleared when the attempt or call ends, rather than `AbortSignal.timeout`: fake timers drive them in tests, and a finished call leaves no timer behind in lume-cli.
- Running out of time is handled in one place, the wait's catch: once the deadline fires, the wait rejects at once and the call throws the last attempt's error.
- Found in review: `docs/modules/platform/files/files.md` said a logo change (three R2 calls, up to about 24 s) answers before the client's 30-second attempt gives up. Decided with the user (2026-12-13): keep the 10 s; such a change reaches the app as 409 `command.in_progress` and may still land. files.md and openapi.md say so; the earlier rationale (one R2 call capped at 8 s) is dropped from the docs.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/89
<!-- SECTION:FINAL_SUMMARY:END -->
