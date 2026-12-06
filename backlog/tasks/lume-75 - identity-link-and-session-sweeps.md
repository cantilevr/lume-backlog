---
id: LUME-75
title: 'identity: link and session sweeps'
status: Done
assignee: []
created_date: '2026-11-27T01:14:00Z'
updated_date: '2026-12-06T17:31:00Z'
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
- [x] #1 Daily, links a day past being used, cancelled or expired, and sessions 30 days past ending, are deleted, and nothing else
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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
- **Tests.** Domain tests for `deadSince` and `endedSince`; a test per sweep, run through the job (so through ShedLock, `Jobs`, the `Dispatcher` as System and the use case), with rows on each side of every cut-off, checking it deletes exactly those the domain says are dead or ended, and nothing else.
- **Docs.** identity `domain.md`, `persistence.md`, `application.md`, `jobs.md`, both use case files; `patterns/retention.md` and `modules/platform/jobs/jobs.md` gain links never issued.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Agreed with the user before building: never-issued links are swept too (the domain doc already says so; the retention and jobs tables didn't); the commands return a count; indexes are added now.

- `deadSince` is never null: an issued link always has an expiry, and an unissued one dies a day after it was requested.
- Postgres won't index `created_at + interval`, since adding an interval to a `timestamptz` is only stable, not immutable. So the deletes compare the plain columns with cut-offs computed in Kotlin. Checked with `EXPLAIN` on 200k rows each in Postgres 18, the tests' major version: both deletes run as a BitmapOr over their two indexes, with no sequential scan.
- `deleteDead` locks its links in id order (`select … order by id for update`, then delete by id), as `lockLinksOf` does: a plain bulk delete locks in heap order, and could deadlock with a person requesting a link at 03:45 while holding two of their dead links. Sessions are only ever locked one at a time, so `deleteEnded` stays a plain delete.
- Both crons say `zone = "UTC"`, so the docs' times hold whatever the JVM's zone.
- The sweeps' tests are `@Isolated`: a sweep deletes across the whole table, so running in parallel it could take rows another test made dead on purpose. Their fixture, `SweptRows`, inserts rows with any timestamps through the repositories.
- Agreed with the user after review: `session_last_used` stays, though it stops the hourly `touch` from being a HOT update (it now writes all four session indexes), since that's one write an hour per active session. A never-issued link can still be issued between its day 1 and day 2, as an expired link can be issued again; the sweep takes it from day 2.
- Follow-ups drafted: DRAFT-9 (scheduled jobs fire during tests at 03:15–04:00 UTC, and a job's test landing in its lock's minute gets `null`); DRAFT-5 already covers tests not running in parallel, which makes `@Isolated` a no-op for now.
- The delete removes rows from the table outright; these tables have no history trigger and the commands aren't logged, so there are no change rows to clean up.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/45
<!-- SECTION:FINAL_SUMMARY:END -->
