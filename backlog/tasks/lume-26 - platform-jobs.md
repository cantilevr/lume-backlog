---
id: LUME-26
title: 'platform: jobs'
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-29T14:25:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-25
type: feature
project: lume-api
ordinal: 26000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/modules/platform/jobs/jobs.md; modules/platform/observability/metrics.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A daily job runs once even with two instances, through the job lock table
- [x] #2 A job runs as System through CurrentCall and sends commands through the dispatcher; until account exists, NoAccountDirectory lists no accounts
- [x] #3 The test clock moves time in tests, and jobs read it
- [x] #4 lume.job.run and lume.job.last_success are measured as patterns/metrics.md says
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `modules/platform/jobs/jobs.md`, `modules/platform/observability/metrics.md`, `patterns/metrics.md`, `patterns/retention.md`, `patterns/time.md`, `modules/platform/persistence/persistence.md`, `modules/platform/security/actors.md` and `modules/platform/testing/testing.md`.

**ShedLock and its table.**
- `shedlock-spring` and `shedlock-provider-jdbc-template` join the build.
- `platform`'s migration `V2__create_shedlock.sql` makes `platform.shedlock (name, lock_until, locked_at, locked_by)`, as ShedLock expects. `afterMigrate.sql` already grants it to `lume_app`. It goes on `TenancyRulesTest`'s list of tables that belong to no account.
- `JobsConfig`, in `platform.jobs`: `@EnableScheduling`, and `@EnableSchedulerLock` with the defaults agreed: at most 10 minutes, at least 1 minute. Its `LockProvider` is `JdbcTemplateLockProvider` on `platform.shedlock`, using the database's time, so the pods' clocks don't matter. A job can set its own times on `@SchedulerLock`.

**`Jobs`, an aspect around every `@SchedulerLock` method** (agreed after review, replacing `jobs.run(name, block)`).
- Binds `CurrentCall(SystemActor, null, clock.instant())` around the method, so its commands go through the dispatcher as System, at the clock's now. A job's method is only its work; the lock's name is the job's name.
- Runs inside ShedLock's lock: `JobsOrder.LOCK` on `@EnableSchedulerLock`, `JobsOrder.RUN` (one after) on `Jobs`. A pod that doesn't get the lock records nothing.
- At startup, refuses to start when a `@Scheduled` method (one or repeated) has no `@SchedulerLock`, or when a lock's name holds `${...}` or `#{...}`.
- Times the run as `lume.job.run`, tags `job` and `outcome` (`done` or `failed`). A failure is rethrown, so the scheduler still sees it.
- On success, sets the job's last success, which `lume.job.last_success` (tag `job`) shows in epoch seconds. When the API starts, `Jobs` finds every `@SchedulerLock` method in the context and registers its gauge under the lock's name, at the start time.
- The log line, the `job` log field and the run's own trace are left to LUME-29.

**`AccountDirectory`.**
- `AccountDirectory.openAccounts(): List<AccountId>`, in `platform.jobs`. `NoAccountDirectory` answers none, declared `@ConditionalOnMissingBean` in an auto-configuration, `JobsDefaults`, as `SecurityDefaults` does the gates.

**The clock.**
- `ClockConfig` stays the one place the real clock is made.
- `TestClock`, a `@TestComponent` marked `@Primary`, in `platform.testing.fixtures`: frozen at the real time when the context starts, moved only by `advance` and `set`. `UseCaseTest` and `WebTest` import it. Tests that move it are `@Isolated`.

**Tests.**
- A fixture job (`TestJobs`, a `@TestComponent` with a `@SchedulerLock` method and no `@Scheduled`, so it never fires on its own) that counts its runs and records the `CurrentCall` its command saw.
- While its first run is held open, a second call, as the second pod's, is skipped; it runs once, and the lock row in `platform.shedlock` holds for at least a minute (`JobLockTest`).
- The command it sends through the dispatcher sees `SystemActor`, and the test clock's now, moved with `advance`.
- `NoAccountDirectory` is the bean with no module's own, and lists no accounts (its own test class, `DefaultAccountDirectoryTest`, as `DefaultGatesTest` does the gates).
- `lume.job.run` counts a done run and a failed one; `lume.job.last_success` exists from startup at the start time, moves on success and not on failure.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before starting: lock defaults of at most 10 minutes and at least 1 minute, from the database's clock; `lume.job.last_success` in epoch seconds, registered from each `@SchedulerLock` name at startup; `TestClock` frozen at the real now and `@Primary`.
- ShedLock 7.11.0, the newest release more than two weeks old. Its JDBC provider makes its own transaction manager over the data source, so taking a lock never goes through `LumeTransactionManager` and never needs an account; `platform.shedlock` has no `account_id`, so no policy applies.
- Agreed after review: `Jobs` became an aspect, so a job can't skip it or name itself differently from its lock. ShedLock 7.11.0's lock is a `MethodProxyScheduledLockAdvisor` taking `@EnableSchedulerLock`'s `order`; both orders are in `JobsOrder`, and `JobLockTest` checks ShedLock's advisor comes before `Jobs` on the job's proxy, so a reorder fails CI.
- `Jobs` refuses to start the API when a `@Scheduled` method has no `@SchedulerLock`: that job would run on every pod, which no test with one instance catches. It's a new row in `conventions.md`'s structural rules.
- From a second fresh review, agreed: a lock's name is a plain string. ShedLock expands `${...}` and `#{...}` in the lock but `Jobs` tags metrics with the name as written, so the two could differ, and a `#{...}` on the method's arguments would make a series per run. `Jobs` refuses such a name at startup.
- Also from that review: the scan reads repeated `@Scheduled` (Kotlin stores them in `@Schedules`); the job's last-success counter is looked up before the run, so a run that succeeded can't then fail; the test JVM runs in `Europe/Lisbon`, so the UTC test passes only because of `connection-init-sql`.
- `lume.job.last_success` has the base unit seconds, so Prometheus shows it as `lume_job_last_success_seconds`, as it shows the timers with `_seconds`.
- Only the pod that takes the lock runs the body, so the other pod's `last_success` stays at its start time. "A job stopped running" therefore has to read the latest value across pods (`max by (job)`), for LUME-78.
- A failed run is rethrown to the scheduler, which logs it. `Jobs`' own line, its `job` and `actor` log fields, and a trace per run are LUME-29's.
- The tests that need Postgres couldn't run locally (Docker wasn't running); they ran in CI's `check`.
- From a fresh review, agreed: ShedLock's database-time SQL writes `timezone('utc', CURRENT_TIMESTAMP)`, a time with no zone, into the `timestamptz` columns, which Postgres reads in the session's zone. Every connection is therefore set to UTC (`spring.datasource.hikari.connection-init-sql`), so a pod or laptop in another zone can't write a lock that looks expired to the others.
- Also from the review: the lock test now holds the first run open while the second call is skipped, instead of two threads that may run one after the other; the start-time test compares with the context's start; `TestClock.withZone` follows the clock instead of a snapshot; jobs.md says an every-minute job lowers `lockAtLeastFor`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/10
<!-- SECTION:FINAL_SUMMARY:END -->
