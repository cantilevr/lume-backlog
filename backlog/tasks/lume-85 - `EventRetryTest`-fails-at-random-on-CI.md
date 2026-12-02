---
id: LUME-85
title: '`EventRetryTest` fails at random on CI'
status: In Progress
assignee: []
created_date: '2026-12-02T12:41:42Z'
updated_date: '2026-12-02T14:13:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-84
type: bug
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
On LUME-40's pull request (lume-api #20, run 46880450780), CI's `check` failed three `EventRetryTest` cases from LUME-39: "a failed delivery is retried by the job once a minute has passed" (line 48: the delivery was already resubmitted before the clock moved), "after a second failure the job waits 2 minutes" (line 60) and "the 10th failed delivery is an error, the ones before it warnings" (line 103). Rerunning the job with no change passed, and they pass locally. LUME-40 doesn't touch events, but it added a Spring context (`IdentityApiTest`) that runs before the platform tests, which may change timing or which contexts exist; the job, the registry and the staleness check may not all read the same clock (each context has its own `TestClock`, Modulith may use its own time or the database's). `patterns/testing.md`: no retries, a flaky test is a bug, fixed or removed the same day.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `EventRetryTest` passes on every run, whatever other test classes run before it, checked by running the whole suite repeatedly (locally and on CI) and by running it after `IdentityApiTest` in one Gradle run
- [ ] #2 The cause is named in the pull request: which clock or which context made a delivery look due, or stuck, too early
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
**The cause.** `TestClock` starts at the real time, with nanoseconds. Spring Modulith stamps a publication with that clock, and Postgres keeps microseconds, rounding: about half the time the stored date is up to 1 µs later than the clock's. `EventRetryTest` then advances the clock by exactly a minute, and `EventRetryJob.isDue` finds the delivery 1 µs short of due, so it's never retried and the test times out. Whether it happens depends on the moment the Spring context started, so every clock-moving test in the context fails, or none does: CI's pattern. Pinning the clock's start to a time ending in 999 ns fails the three tests every time; ending in 1 ns, they pass.

**The fix, agreed with the user:** every moment the app makes is one Postgres keeps exactly.

- `ClockConfig`'s clock ticks in whole microseconds: `Clock.tick(Clock.systemUTC(), 1 µs)`.
- `TestClock` starts, and is set, on a whole microsecond.
- A moment a client sends (`X-Sent-At`, read by `CallFilter`) is truncated to the microsecond as it's read.
- The hand-written truncations go: `JooqCommandLog.inPostgres` and `EventDeliveries.deleteDelivered`'s.
- Tests: `ClockConfigTest` checks the clock is UTC and ticks in microseconds; `CallFilterTest` that a sent moment with nanoseconds is kept to the microsecond.
- Docs: `patterns/time.md`, `modules/platform/jobs/jobs.md`, `modules/platform/testing/testing.md`.
<!-- SECTION:PLAN:END -->
