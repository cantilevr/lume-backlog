---
id: LUME-161
title: 'platform: a job''s commands skip the product check'
status: To Do
assignee: []
created_date: '2026-12-08T15:26:37Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-158
type: feature
project: lume-api
ordinal: 136000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 7 of Cellar: Catalogue, Cleanups.

Built from `command/dispatcher.md`, `security/actors.md` (`CurrentCall.job`), `jobs/jobs.md` and `patterns/tenancy.md`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A command a job sends runs in an account with its product off. The same command from a request is refused with `product.off`.
- [ ] #2 A request that sends the same command is still checked for the product, whatever it sends: only a scheduled job's run is exempt.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
