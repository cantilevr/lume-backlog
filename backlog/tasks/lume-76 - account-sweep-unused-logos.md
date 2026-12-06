---
id: LUME-76
title: 'account: sweep unused logos'
status: Done
assignee: []
created_date: '2026-11-27T01:14:00Z'
updated_date: '2026-12-06T18:02:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-75
type: feature
project: lume-api
ordinal: 76000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching.

Built from: lume-api docs/modules/account/use-cases/sweep-unused-logos.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Daily, each account's logo files that aren't its current logo and were written a day or more ago are deleted
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
A daily job in `account` that sends one `SweepUnusedLogos` command per open account, as the `SystemActor`, each claimed under its account (account `jobs.md`, `use-cases/sweep-unused-logos.md`).

- **Use case.** `SweepUnusedLogos` (`LOGOS_SWEEP`, already declared and held by the system), `Command(account) : Command<Unit>, ForAccount`. It reads the account through `AccountReader.get`, asks `LogoFiles.unused(account, its current logo)`, and passes those keys to `LogoFiles.delete`. It writes no rows, so it leaves no change rows in the history.
- **`LogoFiles`.** `unused(account, current)` lists `FileKeys.prefix(account, Module.ACCOUNT)` and answers every key other than the current logo whose `modifiedAt` is over a day before the clock's now (`KEPT_UNUSED`, 1 day). `delete(keys)` deletes each through `FileStore.delete`. A file copied by a change still in progress, or by one that just failed, is younger than a day, so it's kept until a later sweep.
- **Job.** `adapter/job/UnusedLogoSweep`: `sweep-unused-logos`, 04:15 UTC, after identity's sweeps. It sends the command for each of `AccountDirectory.openAccounts()`, in turn. If one fails (R2 doesn't answer), the run fails and is logged, as every job's failure is, and the next day's run picks up every account again.
- **Tests.** `UnusedLogoSweepTest`, run through the job (so through ShedLock, `Jobs`, the `Dispatcher` as System with a claim, and the use case), `@Isolated` since it moves the `TestClock`. For its own accounts it puts files on each side of the one-day cut-off, the current logo among the old ones and a logo under another account's prefix, and checks exactly the old files that aren't the current logo are deleted. It also checks one `account:logos:sweep` is logged under each of its accounts.
- **Docs.** account `application.md` (`LogoFiles.unused`, `delete` and the cut-off), `jobs.md` (schedule and lock), `use-cases/sweep-unused-logos.md`; `patterns/files.md` and `modules/platform/jobs/jobs.md`, whose wording becomes files written over a day ago and no longer an account's logo.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Agreed with the user before building: a file is old enough to sweep when it was written over a day ago (R2's modified time), as the use case doc says, not a day after it stopped being the logo. A logo replaced just before the sweep is deleted in that run.

- The cut-off is inclusive: a file written exactly a day before the run is swept, as LUME-75's sweeps take rows exactly at theirs.
- The command answers `Unit`, as its use case says, so the job returns nothing and its line has no `count`.
- The test checks it catches both halves of the rule: with the current-logo check removed, or the cut-off made exclusive, it fails.
- A fresh review found no correctness issue: a logo change racing the sweep only ever makes a new key, copied with a fresh modified time, so nothing current-and-old can appear after the sweep reads the logo. Its doc fixes are in the last commit.
- Left as they are: a run stops at the first failing account, as `DeleteOldCommands` does, so on a bad day the accounts after it (the newest, ids being UUIDv7) wait a day; and an R2 error other than `Unavailable` (a 403) leaves that account's claim `running`, as it would for any command. Scheduled jobs firing during tests (04:15 UTC here) is DRAFT-9.
- Pending files are under `pending/`, outside the listed prefix, so the sweep never sees them; the test keeps an old one to show it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/46
<!-- SECTION:FINAL_SUMMARY:END -->
