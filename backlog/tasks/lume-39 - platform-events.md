---
id: LUME-39
title: 'platform: events'
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-02T10:10:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-31
  - LUME-35
  - LUME-37
  - LUME-38
  - LUME-5
  - LUME-8
type: feature
project: lume-api
ordinal: 39000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/platform/event/events.md, patterns/events.md, platform/jobs/jobs.md, patterns/metrics.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A listener gets an event after its publisher's commit, never after a rollback
- [x] #2 A failed delivery is retried by the "Retry events" job every minute, and delivered events over 90 days old are deleted daily
- [x] #3 The trace continues from the publisher into the listener; lume.event.delivery and lume.event.stuck are measured
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Registry: add `spring-modulith-starter-jdbc`; Flyway `V5` creates `platform.event_publication` in Modulith 2's shape (`status`, `completion_attempts`, `last_resubmission_date`), on the list of tables that belong to no account. Modulith's schema creation is off, completion mode `UPDATE`, no republishing on restart.
- `event`: `EventId` (UUIDv7), `EventHeader`, `Event`, `AccountEvent` (an abstract class that checks its header has an account and a command when it's made), the `EventPublisher` port and `ModulithEventPublisher`: `header()` from `CurrentCall`, the open transaction's account, the running command and the current span's `traceparent`; `publish` fails loudly outside a transaction.
- `@Listener("<module>:<name>")`: `@Async` on the listeners' executor plus `@TransactionalEventListener(id = name)`, so the name is the registry's `listener_id`. `Listening` is an aspect around it: continues the trace from the header, binds `CurrentCall` as System, `causedBy` the event's actor, `causedByCommand` the event's command, and the command id UUIDv5(event id, listener name); counts any refusal but trying later as delivered (skipped); times `lume.event.delivery`; writes a failure as WARN, ERROR on the 10th attempt, and rethrows so the row is marked failed.
- Listeners run on their own executor of 4 threads; its uncaught-exception handler is `LoggedFailures`, which skips failures `Listening` wrote.
- `causedByCommand` on `CurrentCall`, written by the claim into the command log's `caused_by`.
- `Actor` serialized with a `kind` type tag (anonymous, person, admin, system).
- Jobs: Retry events (every minute) resubmits failed rows that are due, 1 minute after the first failure then doubling, capped at 60; Delete delivered events (daily) deletes completed rows over 90 days old, returning the count. Modulith's staleness check marks rows published, processing or resubmitted for over 5 minutes as failed.
- `EventMetrics`: `lume.event.stuck` per listener, every listener registered at startup; two listeners with one name refuse to start.
- Tests through a test-module event and listener; docs updated.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Modulith 2 writes `completion_attempts = 1` when it publishes and adds one per resubmission, so it counts attempts started, not failures. A delivery's attempt is that number; a `FAILED` row's failures equal it, an in-flight row's are one less. The backoff is `2^(failures - 1)` minutes after the last attempt (`last_resubmission_date`, which starts as the publication date).
- Modulith's completion advisor already runs outside `Listening` (its interceptor's order is highest precedence + 10), so no ordering is configured.
- Modulith's JDBC auto-configuration connects at startup to learn the database's type, which broke `HealthTest`'s start without a database. `EventsConfig` replaces that bean with `POSTGRES`; the bean is package-private and not conditional, so it's swapped by a `BeanDefinitionRegistryPostProcessor`.
- The registry uses our `Clock` bean, so `TestClock` drives publication, completion, staleness and resubmission dates in tests.
- In tests, every context would run Retry events every minute and Modulith's staleness check, acting on other tests' rows by the shared `TestClock`. `src/test/resources/config/application.yaml` turns the retry schedule off (`lume.events.retry-cron: "-"`) and slows the staleness check to daily; tests call the job's target past the lock.
- A listener whose command throws leaves its claim running for a minute (`command-log.md`), so a retry inside that minute fails with `command.in_progress` and waits for the next. The first retry is due a minute after the failure, so this rarely costs more than one round.
- Known limits, kept on purpose and written in `events.md`: Retry events reads only the 100 oldest failed deliveries, so 100 stuck ones hold back newer retries; the stale check measures from publication or resubmission, so a delivery queued or running past 5 minutes is delivered again (outside calls must time out well under that).
- The refusal log level: `events.md` said a listener's first refusal is a WARN, `logging.md` that a refusal is never one. Agreed: WARN on the first attempt only, when it can't be a replay, read from the attempt rather than a marker on replayed refusals; a fresh refusal after earlier failures is INFO with its code.
- Agreed departures from the plan's docs: listeners are a `@Listener` annotation wrapped by the `Listening` aspect, not an explicit `Listening.handle` call; `AccountEvent` is an abstract class taking its header, so it can check it when made.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/18
<!-- SECTION:FINAL_SUMMARY:END -->
