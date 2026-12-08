---
id: LUME-163
title: 'cellar: sweep unused files'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:42Z'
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
