---
id: LUME-99
title: 'platform: each job''s interval'
status: In Progress
assignee: []
created_date: '2026-12-07T10:27:11Z'
updated_date: '2026-12-07T10:29:00Z'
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
- [ ] #1 /actuator/prometheus shows lume_job_interval_seconds for every job: 86400 for each daily job, and 60 for retry-events, whose cron comes from lume.events.retry-cron
- [ ] #2 A schedule with uneven gaps shows its longest gap: a weekday-only cron shows 3 days
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- **`JobInterval`** (`platform/jobs`): works out a job's interval from its `@Scheduled` annotations, as a `Duration`.
  - A cron: the longest gap between its runs over the next 8 days, from the clock's now, in its `zone` (the JVM's zone when none is set, as Spring does). Several `@Scheduled` on one method are merged into one list of runs first.
  - `fixedRate` and `fixedDelay` (and their `...String` forms, in `timeUnit` or ISO-8601): their duration.
  - Placeholders (`${...}`) are resolved from the `Environment` first, so `retry-events` reads `lume.events.retry-cron`.
  - A schedule that is off (`"-"`) gives no interval.
- **`Jobs`** registers a gauge `lume.job.interval`, base unit seconds, tagged `job`, for each locked method that has a schedule, beside `lume.job.last_success`. Prometheus shows it as `lume_job_interval_seconds`. A job that is off, or a lock with no `@Scheduled`, has none, so no alert can read it as stopped.
- **Docs**, same PR: `patterns/metrics.md` (the table of our metrics, and "What each alert reads" for "A job stopped running"), `modules/platform/observability/metrics.md` (diagram and the gauge), `modules/platform/jobs/jobs.md` (diagram).
- **Tests**:
  - `MetricsTest`: the scrape shows `lume_job_interval_seconds` at 86400 for each daily job.
  - `JobIntervalTest` (unit): a placeholder cron resolved to every minute is 60 s; a weekday-only cron is 3 days; two crons on one method merge; `fixedRate`/`fixedDelay` give their duration; `"-"` gives none.
<!-- SECTION:PLAN:END -->
