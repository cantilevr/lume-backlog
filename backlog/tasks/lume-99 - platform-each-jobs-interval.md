---
id: LUME-99
title: 'platform: each job''s interval'
status: Done
assignee: []
created_date: '2026-12-07T10:27:11Z'
updated_date: '2026-12-07T10:59:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-76
type: feature
project: lume-api
ordinal: 77500
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching.

Built from: lume-api docs/patterns/metrics.md, modules/platform/observability/metrics.md, modules/platform/jobs/jobs.md

`Jobs` registers a gauge `lume.job.interval` (seconds) for each job, so LUME-78's "A job stopped running" compares `lume.job.last_success` against twice each job's own interval, with no list of jobs in lume-infra:

```
timestamp(lume_job_last_success_seconds) - lume_job_last_success_seconds > 2 * lume_job_interval_seconds
```

Agreed in chat (2026-12-07):
- A job's interval is the longest gap between its runs over the next 8 days, in its cron's `zone`, so an uneven or weekly schedule is covered.
- `fixedRate` and `fixedDelay` are supported: the interval is their duration. Placeholders (`${...}`) are resolved first, as `retry-events`' `lume.events.retry-cron` is.
- The docs above get the gauge, and the "What each alert reads" row for "A job stopped running", in the same pull request.

```mermaid
classDiagram
  class Jobs {
    -lastSuccess: Map~String, AtomicLong~
    +afterSingletonsInstantiated()
    +run(call, lock)
  }
  class JobInterval {
    +of(scheduled: Scheduled, resolver): Duration
  }
  Jobs ..> JobInterval : the longest gap of each job's schedule
  Jobs ..> MeterRegistry : registers lume.job.last_success, lume.job.interval
```

```mermaid
sequenceDiagram
  participant S as Spring (startup)
  participant J as Jobs
  participant I as JobInterval
  participant M as MeterRegistry
  S->>J: afterSingletonsInstantiated()
  J->>J: find @Scheduled + @SchedulerLock methods
  loop each job
    J->>I: of(@Scheduled, resolver)
    I-->>J: longest gap over the next 8 days
    J->>M: gauge lume.job.interval{job} (seconds)
  end
```
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 /actuator/prometheus shows lume_job_interval_seconds for every job: 86400 for each daily job, and 60 for retry-events, whose cron comes from lume.events.retry-cron
- [x] #2 A schedule with uneven gaps shows its longest gap: a weekday-only cron shows 3 days
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- **`JobInterval`** (`platform/jobs`): works out a job's interval from its `@Scheduled` annotations, as a `Duration`.
  - Crons: the longest gap between their runs from the clock's now until each has run past 8 days ahead, in each one's `zone` (the JVM's when none is set, as Spring does). Several `@Scheduled` on one method, or one lock name on several methods, are merged into one list of runs first, cut where the first of them passes the 8 days, so a fast cron ending early never shows a false gap.
  - `fixedRate` and `fixedDelay`, read with Spring's own parser (`5m`, `PT5M`, or a number in `timeUnit`): their duration. Beside other schedules, the shortest fixed one wins, since no gap can be longer.
  - Placeholders (`${...}`) are resolved from the `Environment` first, so `retry-events` reads `lume.events.retry-cron`.
  - A schedule that is off (`"-"`) gives no interval.
- **`Jobs`** registers a gauge `lume.job.interval`, base unit seconds, tagged `job`, for each locked method that has a schedule, beside `lume.job.last_success`. Prometheus shows it as `lume_job_interval_seconds`. A job that is off, or a lock with no `@Scheduled`, has none, so no alert can read it as stopped.
- **Docs**, same PR: `patterns/metrics.md` (the table of our metrics, and "What each alert reads" for "A job stopped running"), `modules/platform/observability/metrics.md` (diagram and the gauge), `modules/platform/jobs/jobs.md` (diagram).
- **Tests**:
  - `MetricsTest`: every job with a `last_success` gauge, other than `retry-events` (off in tests), shows 86400, and they're exactly the five daily jobs.
  - `JobsIntervalTest`: the real `EventRetryJob` shows 60 from its setting's default, and 300 when the setting says every 5 minutes; a weekday-only cron is 3 days; crons of the same or different frequencies merge; fixed rates and delays (including `2h` and 500 ms) give their duration; a fixed rate beside a cron wins; `"-"` and a lock with no schedule give none.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `Jobs` now takes the `Environment` and builds `JobInterval` from it; `JobInterval` isn't a bean of its own, since only `Jobs` uses it.
- The run after the 8 days is included, so a cron rarer than the window (a monthly one) still shows its real gap.
- A fresh-context review found that `delete-old-commands` and `delete-delivered-events` had no `zone`, so in the tests' Europe/Lisbon JVM a clock change within 8 days showed 23 or 25 hours, failing `MetricsTest` two weeks a year. Both now set `zone = "UTC"`, like the other daily jobs; production's JVM already runs in UTC, so their run time doesn't change.
- It also found that merging crons of different frequencies cut each at its own 8 days, showing a false gap at the end, and that `fixedDelayString = "5m"`, which Spring accepts, stopped the API starting. Both are fixed and tested.
- `#{...}` (SpEL) in a cron isn't read, only `${...}`; no job uses it.
- Tests turn `retry-events` off (`lume.events.retry-cron: "-"`), so the test context has no interval for it; the setting's path is covered by `JobIntervalTest`, and production by the check below.
- For LUME-78: only the pod holding the lock moves `last_success`, so the rule takes the newest success per job: `min by (job) (timestamp(lume_job_last_success_seconds) - lume_job_last_success_seconds) > 2 * max by (job) (lume_job_interval_seconds)`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/48
<!-- SECTION:FINAL_SUMMARY:END -->
