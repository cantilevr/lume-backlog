---
id: LUME-99
title: 'platform: each job''s interval'
status: To Do
assignee: []
created_date: '2026-12-07T10:27:11Z'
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
