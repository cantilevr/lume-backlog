---
id: LUME-115
title: Scheduled jobs stay off during lume-api's tests
status: To Do
assignee: []
created_date: '2026-12-06T17:28:14Z'
updated_date: '2026-12-08T17:27:03Z'
labels: []
dependencies: []
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Scheduling is on in lume-api's test context (`JobsConfig` has `@EnableScheduling`), and the daily jobs have fixed crons: `delete-old-commands` at 03:15, `delete-delivered-events` at 03:30, and, from LUME-75, `sweep-dead-links` at 03:45 and `sweep-ended-sessions` at 04:00 UTC. A test run that crosses one of those minutes fires the real job, against `TestClock`, beside the tests. The job takes its ShedLock lock for at least a minute (`defaultLockAtLeastFor`), so a test calling the job itself in that minute (`DeleteOldCommandsTest`, `DeleteDeliveredEventsTest`, `DeadLinkSweepTest`, `EndedSessionSweepTest`) gets `null` back and fails; the sweep could also delete rows another test made dead on purpose.

`EventRetryJob` already avoids this: its cron is the property `lume.events.retry-cron`, which `src/test/resources/config/application.yaml` sets to `"-"`, Spring's disabled cron. The daily jobs could take theirs the same way, defaulting to today's times, with each set to `"-"` in the test config; `Jobs` only requires the lock name to be plain, not the cron. Found in the fresh review of LUME-75 (lume-api PR #45).

Built from: lume-api docs/modules/platform/jobs/jobs.md; docs/patterns/testing.md

Integration branch: chore/jobs-off-in-tests
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 No job fires on its own schedule while lume-api's tests run; each job's test runs it itself
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
