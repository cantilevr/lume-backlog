---
id: LUME-163
title: 'cellar: sweep unused files'
status: In Progress
assignee: []
created_date: '2026-12-08T15:26:42Z'
updated_date: '2026-12-12T17:33:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-162
type: feature
project: lume-api
ordinal: 138000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 7 of Cellar: Catalogue, Cleanups.

Built from cellar `use-cases/sweep-unused-files.md` and `jobs.md` (technical sheets; imports' files come with Import). Adds `FILES_SWEEP`, held by the system, to `CellarPermissions`; builds `WineReader.filesInUse` (sheets only), `WineRepository.sheetKeys`, and `UnusedCellarFileSweep`, daily at 04:45 UTC under the lock `sweep-unused-cellar-files`, sending `SweepUnusedFiles`.

This task closes the slice. Check, in production: - the next day's logs show both jobs ran, with one sweep command logged per account (the sweeps answer `Unit`, so there are no counts); - an old unused photo and an old unused sheet are gone from `lume-files`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every day, in every account, Cellar on or off, sheet files no wine points to, written a day or more ago, are deleted.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `cellar/use-cases/sweep-unused-files.md` and `cellar/jobs.md`, sheets only (imports' files come with Import), the same way as `listing`'s photo sweep (LUME-162):

- `CellarPermissions.FILES_SWEEP` (`cellar:files:sweep`), held by the system only.
- `WineRepository.sheetKeys(account)`: every wine's sheet in the account, each once, filtered by the account as `patterns/tenancy.md` says (as `photoKeys(account)` in LUME-162); `cellar/application.md` and `persistence.md` updated to show it.
- `WineReader.filesInUse(@InAccount account)`: the sheets, for now.
- `SweepUnusedFiles` (`Command<Unit>, ForAccount`): `FileIntake.unused(account, CELLAR, filesInUse)`, then `delete`. Public only until Import, per `platform/files/files.md`.
- `UnusedCellarFileSweep`: daily at 04:45 UTC (`lume.cellar-files.sweep-unused-cron`, set to `-` in the tests), lock `sweep-unused-cellar-files`, one `SweepUnusedFiles` per open account, Cellar on or off.
- Docs: configuration, `cellar/jobs.md`, `platform/jobs/jobs.md`, the use case's file; `openapi.json` regenerated; `MetricsTest`'s jobs.
- Tests: the job deleting old unused sheets in every account (Cellar off included) and keeping current sheets, recent files, `listing`'s photos and pending files; `sheetKeys`; the permissions.
<!-- SECTION:PLAN:END -->
