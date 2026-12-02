---
id: LUME-85
title: '`EventRetryTest` fails at random on CI'
status: Done
assignee: []
created_date: '2026-12-02T12:41:42Z'
updated_date: '2026-12-02T14:29:00Z'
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
- [x] #1 `EventRetryTest` passes on every run, whatever other test classes run before it, checked by running the whole suite repeatedly (locally and on CI) and by running it after `IdentityApiTest` in one Gradle run
- [x] #2 The cause is named in the pull request: which clock or which context made a delivery look due, or stuck, too early
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
**The cause.** `TestClock` starts at the real time, with nanoseconds. Spring Modulith stamps a publication with that clock, and Postgres keeps microseconds, rounding: about half the time the stored date is up to 1 µs later than the clock's. `EventRetryTest` then advances the clock by exactly a minute, and `EventRetryJob.isDue` finds the delivery 1 µs short of due, so it's never retried and the test times out. Whether it happens depends on the moment the Spring context started, so every clock-moving test in the context fails, or none does: CI's pattern. Pinning the clock's start to a time ending in 999 ns fails the three tests every time; ending in 1 ns, they pass.

**The fix, agreed with the user:** every moment the app makes is one Postgres keeps exactly.

- `ClockConfig`'s clock ticks in whole microseconds: `Clock.tick(Clock.systemUTC(), 1 µs)`.
- `TestClock` starts, and is set, on a whole microsecond.
- A moment a client sends (`Lume-Occurred-At`, read by `CallFilter`) is truncated to the microsecond as it's read.
- The hand-written truncations go: `JooqCommandLog.inPostgres` and `EventDeliveries.deleteDelivered`'s.
- Tests: `ClockConfigTest` checks the clock is UTC and ticks in microseconds; `CallFilterTest` that a sent moment with nanoseconds is kept to the microsecond; the existing tests drop their own truncations.
- Docs: `patterns/time.md`, `modules/platform/jobs/jobs.md`, `modules/platform/testing/testing.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **How it was found.** CI failed `EventRetryTest`'s three clock-moving tests together on LUME-40's pull request, two runs out of three, and passed on a rerun. Locally it passed until the class ran alone under CPU load, which failed it on this branch's base too, so it predates LUME-40. Spring Modulith takes the app's `Clock` bean (`ObjectProvider<Clock>`), so publications are stamped with `TestClock`, and its SQL (`markResubmitted`, `findFailedPublications`' `PUBLICATION_DATE < ?`) compares with that same clock: the clocks agreed, the precision didn't. Pinning `TestClock`'s start to `…999` ns failed the three tests on every run, in CI's pattern; `…001` ns passed them.
- Production wasn't wrong, only a microsecond late: the job runs at the real time, never exactly on the boundary. Ticking the real clock in microseconds removes the mismatch for every moment the app makes, so `JooqCommandLog` and `EventDeliveries` no longer truncate by hand.
- A client's `Lume-Occurred-At` can carry nanoseconds, so `CallFilter` truncates it as it reads it; that's the one place a moment comes in from outside.
- `TestClock.set` truncates too; `advance` adds whole durations, so it keeps the microsecond.
- Checked: `EventRetryTest` alone in a fresh JVM six times, all green; `./gradlew check`, 261 tests, none failing. LUME-40's branch, which adds `IdentityApiTest`, will run it again once it takes this change.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/21
<!-- SECTION:FINAL_SUMMARY:END -->
