---
id: LUME-75
title: 'identity: link and session sweeps'
status: In Progress
assignee: []
created_date: '2026-11-27T01:14:00Z'
updated_date: '2026-12-06T16:41:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-74
type: feature
project: lume-api
ordinal: 75000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching.

Built from: lume-api docs/modules/identity/use-cases/delete-dead-links.md, delete-ended-sessions.md, jobs.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Daily, links a day past being used, cancelled or expired, and sessions 30 days past ending, are deleted, and nothing else
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Two daily jobs in `identity`, each sending one command through the `Dispatcher` as the `SystemActor`, outside any account, neither claimed nor logged (identity's `jobs.md`, `delete-dead-links.md`, `delete-ended-sessions.md`).

- **Domain.** `MagicLink.deadSince: Instant?` is the earliest of used, cancelled or expired, or `createdAt + 1 day` for a link never issued; `isDead(now)` is `deadSince <= now`. `Session.endedSince: Instant` is the earlier of `endedAt` and `expiresAt`, since a session signed out after expiring had already ended.
- **Use cases.** `DeleteDeadLinks` (`LINKS_DELETE_DEAD`) → `LinkStore.deleteDead()` → `MagicLinkRepository.deleteDead(now)`; `DeleteEndedSessions` (`SESSIONS_DELETE_ENDED`) → `SessionStore.deleteEnded()` → `SessionRepository.deleteEnded(now)`. Each returns the rows it deleted, so the job's line shows it as `count`.
- **Bulk deletes.** Links whose `deadSince` is over a day ago: `least(used_at, cancelled_at, expires_at) <= now - 1 day`, or never issued and created over 2 days ago. Sessions whose `endedSince` is over 30 days ago: `ended_at <= now - 30 days` or `last_used_at <= now - 60 days`.
- **Indexes** (identity `V5`), so neither delete scans its table: an expression index on `least(used_at, cancelled_at, expires_at)` and a partial index on `created_at` where `issued_at is null` for links; `ended_at` (where not null) and `last_used_at` for sessions. Each predicate is written so Postgres can OR the two indexes; adding an interval isn't immutable, so the indexed expressions avoid it. jOOQ's generated code is refreshed.
- **Jobs.** `adapter/job/DeadLinkSweep` (`sweep-dead-links`, 03:45 UTC) and `EndedSessionSweep` (`sweep-ended-sessions`, 04:00 UTC), after the platform's jobs.
- **Races.** A reissue holding an expired link's lock makes the delete wait, and Postgres rechecks the row and keeps it; a delete first makes the reissue find nothing and answer `null`, as for a cancelled link. Live links and active sessions are never candidates.
- **Tests.** Domain tests for `deadSince` and `endedSince`; a use case test per command with rows on each side of every cut-off, checking the bulk delete removes exactly those the domain says are dead or ended, and nothing else; a test that each job sends its command as System.
- **Docs.** identity `domain.md`, `persistence.md`, `application.md`, `jobs.md`, both use case files; `patterns/retention.md` and `modules/platform/jobs/jobs.md` gain links never issued.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Agreed with the user before building: never-issued links are swept too (the domain doc already says so; the retention and jobs tables didn't); the commands return a count; indexes are added now.
<!-- SECTION:NOTES:END -->
