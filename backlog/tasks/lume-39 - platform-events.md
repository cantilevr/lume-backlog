---
id: LUME-39
title: 'platform: events'
status: In Progress
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-02T01:47:00Z'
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
- [ ] #1 A listener gets an event after its publisher's commit, never after a rollback
- [ ] #2 A failed delivery is retried by the "Retry events" job every minute, and delivered events over 90 days old are deleted daily
- [ ] #3 The trace continues from the publisher into the listener; lume.event.delivery and lume.event.stuck are measured
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Registry: add `spring-modulith-starter-jdbc` and Modulith's Jackson serialization; Flyway `V5` creates `platform.event_publication` in Modulith 2's shape (`status`, `completion_attempts`, `last_resubmission_date`), on the list of tables that belong to no account. Modulith's schema creation is off, completion mode `UPDATE`, no republishing on restart.
- `event`: `EventId` (UUIDv7), `EventHeader`, `Event`, `AccountEvent` (checks its header has an account and a command), the `EventPublisher` port and `ModulithEventPublisher`: `header()` from `CurrentCall`, the running command and the current span's `traceparent`; `publish` fails loudly outside a transaction.
- `@Listener("<module>:<name>")`: `@Async` plus `@TransactionalEventListener(id = name)`, so the name is the registry's `listener_id`. `Listening` is an aspect around it: continues the trace from the header, binds `CurrentCall` as System, `causedBy` the event's actor, `causedByCommand` the event's command, and the command id UUIDv5(event id, listener name); counts `already_done`, a stored refusal and `id_reused` as delivered (skipped); times `lume.event.delivery`; writes a failure as WARN, ERROR on the 10th, and rethrows so the row is marked failed.
- Listeners run on their own executor of 4 threads; its uncaught-exception handler skips failures `Listening` wrote.
- `causedByCommand` on `CurrentCall`, written by the claim into the command log's `caused_by`.
- Actor serialized with a `kind` type tag (anonymous, person, admin, system).
- Jobs: Retry events (every minute) resubmits failed rows that are due, 2^attempts minutes after the last attempt, capped at 60; Delete delivered events (daily) deletes completed rows over 90 days old, returning the count. Modulith's staleness check marks rows published, processing or resubmitted for over 5 minutes as failed.
- `EventMetrics`: `lume.event.stuck` per listener, every known listener registered at 0.
- Tests through a test-module event and listeners; docs updated (`event/events.md`, `patterns/events.md`, `persistence.md`, `jobs.md`, `observability/metrics.md`, `command/command-log.md`).
<!-- SECTION:PLAN:END -->
