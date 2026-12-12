---
id: LUME-161
title: 'platform: a job''s commands skip the product check'
status: Done
assignee: []
created_date: '2026-12-08T15:26:37Z'
updated_date: '2026-12-12T17:05:00Z'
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
- [x] #1 A command a job sends runs in an account with its product off. The same command from a request is refused with `product.off`.
- [x] #2 A request that sends the same command is still checked for the product, whatever it sends: only a scheduled job's run is exempt.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `command/dispatcher.md`, `security/actors.md` (`CurrentCall.job`), `jobs/jobs.md` and `patterns/tenancy.md`, which already describe the change.

- **`CurrentCall`** gets `job: String? = null`, the job's lock name. Only `Jobs` sets it.
- **`Jobs`** binds `CurrentCall(SystemActor, null, now, job = lock.name)` around a job's body.
- **`Admission`** skips the product check when `CurrentCall.job` is set. The permission check is unchanged, so System still needs each command's permission.
- `CallFilter` and `Listening` are unchanged, so a request's or a listener's call has no `job`.
- **Tests:**
  - `TestJobs` gets a job that sends `TestProductCommand`.
  - `JobsTest`: a job's product command runs in an account with the product off.
  - `DispatcherTest`: the same command from System outside a job is refused with `product.off`.
- **Docs:** they already say all of this, and they match the code, so they're unchanged.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- detekt's `ComplexCondition` limit moved the account and product part of the check into `Admission.hasProduct`.
- The dispatcher copies `CurrentCall` with only a new `commandId`, so `job` carries through to the use case. `Listening` and `CallFilter` build a new call without `job`, so neither a listener's command nor a request's inherits the exemption.
- Review: a fresh reviewer raised two findings, and both are settled.
  - A `CallFilterTest` test sent invented headers to show a request is never a job's. No code reads those headers, so the test couldn't fail. It was removed in `063dde0`. AC2 rests on the `DispatcherTest` System test.
  - The reviewer conceded the empty first commit: the workflow requires it, and the squash drops it.
- Out of scope, noticed in passing: `dispatcher.md` says a product's use case that isn't `ForAccount` (Cellar's public queries) skips the product check. `Admission` still refuses one with `product.off`. No task covers it yet.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/85
<!-- SECTION:FINAL_SUMMARY:END -->
