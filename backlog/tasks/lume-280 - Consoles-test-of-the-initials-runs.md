---
id: LUME-280
title: Console's test of the initials runs
status: Done
assignee: []
created_date: '2026-12-16T13:24:02Z'
updated_date: '2026-12-17T19:49:00Z'
labels:
  - console
dependencies: []
type: bug
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: bug/ui-ts-tests

`test/ui/initials.test.ts` never runs. `vitest.config.ts`'s browser project takes only `test/ui/**/*.test.tsx`, and its jsdom project excludes `test/ui/**`, so a `.ts` test under `test/ui/` is in neither and `pnpm test` passes without it. `initials.ts`'s logic is untested, though the Testing pattern says every file with logic has a test, and any other `.ts` test added under `test/ui/` would be skipped the same way. Found while building LUME-243.

Not part of Cellar: Shared catalogue.

Built from lume-console `docs/patterns/testing.md` (where tests live, `test/ui/` in browser mode) and `vitest.config.ts`.

Docs to update: none, unless the fix changes which files `test/ui/` runs in browser mode, which `testing.md` then says.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `pnpm test` runs `test/ui/initials.test.ts`, and a failing assertion in it fails the run
- [x] #2 A test file under `test/ui/` runs whichever of `.ts` or `.tsx` it ends in
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Integration branch: `cellar/shared-catalogue`, as the user asked, in place of the task's `bug/ui-ts-tests`.

- In `vitest.config.ts`, widen the `ui` project's `include` from `test/ui/**/*.test.tsx` to `test/ui/**/*.test.{ts,tsx}`, as the `unit` project's. The `unit` project already excludes `test/ui/**`, so every test under `test/ui/` runs in exactly one project, the browser one, which is what `docs/patterns/testing.md` already says ("`test/ui/` runs in Vitest's browser mode").
- Run `pnpm test` and check `initials.test.ts` runs and passes; break one of its assertions locally and check the run fails.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `docs/patterns/testing.md` and `docs/conventions.md` already say all of `test/ui/` runs in browser mode; the config fell short of that, so the fix brings the code in line and no doc changes.
- `test/ui/`'s shared helpers (`control-height.ts`, `breakpoints.ts`) don't match `*.test.*`, so they still aren't run as tests.
- Reviewed by a fresh-context reviewer: no findings left. It raised the branch's empty first commit, then conceded it, since the squash merge drops that commit.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/78
<!-- SECTION:FINAL_SUMMARY:END -->
