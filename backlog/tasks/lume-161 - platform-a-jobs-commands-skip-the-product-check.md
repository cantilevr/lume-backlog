---
id: LUME-161
title: 'platform: a job''s commands skip the product check'
status: In Progress
assignee: []
created_date: '2026-12-08T15:26:37Z'
updated_date: '2026-12-12T16:47:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `command/dispatcher.md`, `security/actors.md` (`CurrentCall.job`), `jobs/jobs.md` and `patterns/tenancy.md`, which already describe the change.

- **`CurrentCall`** gets `job: String? = null`, the job's lock name. Only `Jobs` sets it.
- **`Jobs`** binds `CurrentCall(SystemActor, null, now, job = lock.name)` around a job's body.
- **`Admission`** skips the product check when `CurrentCall.job` is set. The permission check is unchanged, so System still needs each command's permission.
- `CallFilter` and `Listening` are unchanged, so a request's or a listener's call has no `job`, whatever the request sends.
- **Tests:**
  - `TestJobs` gets a job that sends `TestProductCommand`.
  - `JobsTest`: a job's product command runs in an account with the product off.
  - `DispatcherTest`: the same command from System outside a job is refused with `product.off`.
  - `CallFilterTest`: a request's call has no job, even when it sends a header naming one.
- **Docs:** they already say all of this. They're checked against the code and left as they are, unless the code shows they're wrong.
<!-- SECTION:PLAN:END -->
