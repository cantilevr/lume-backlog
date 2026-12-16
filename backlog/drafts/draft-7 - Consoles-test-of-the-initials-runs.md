---
id: DRAFT-7
title: Console's test of the initials runs
status: Draft
assignee: []
created_date: '2026-12-16T13:24:02Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`test/ui/initials.test.ts` never runs. `vitest.config.ts`'s browser project takes only `test/ui/**/*.test.tsx`, and its jsdom project excludes `test/ui/**`, so a `.ts` test under `test/ui/` is in neither and `pnpm test` passes without it. `initials.ts`'s logic is untested, though the Testing pattern says every file with logic has a test, and any other `.ts` test added under `test/ui/` would be skipped the same way. Found while building LUME-243.

Not part of Cellar: Shared catalogue: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

Built from lume-console `docs/patterns/testing.md` (where tests live, `test/ui/` in browser mode) and `vitest.config.ts`.

Docs to update: none, unless the fix changes which files `test/ui/` runs in browser mode, which `testing.md` then says.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `pnpm test` runs `test/ui/initials.test.ts`, and a failing assertion in it fails the run
- [ ] #2 A test file under `test/ui/` runs whichever of `.ts` or `.tsx` it ends in
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
