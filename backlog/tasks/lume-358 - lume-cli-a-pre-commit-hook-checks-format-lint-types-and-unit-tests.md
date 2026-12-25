---
id: LUME-358
title: 'lume-cli: a pre-commit hook checks format, lint, types and unit tests'
status: In Progress
assignee: []
created_date: '2026-12-21T03:10:23Z'
updated_date: '2026-12-25T19:02:00Z'
labels:
  - cli
dependencies: []
type: chore
project: lume-cli
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Locally, lume-cli runs only `.githooks/commit-msg` (commitlint). A format, lint, type or unit test failure is found by CI after the push, which costs a round trip and a fix-up commit. A `pre-commit` hook in `.githooks/`, which `core.hooksPath` already points at, catches it before the commit exists.

It runs what CI's check runs short of the build and the end-to-end tests: `pnpm format:check` (Prettier), `pnpm lint` (ESLint), `pnpm typecheck`, `pnpm test` (Vitest). Timed on 2026-12-21, a full run takes about 1 second, cheap enough for every commit. The Playwright end-to-end tests need Docker and lume-api's image, so they stay in CI.

How it works, the same in every repo:
- A plain script, `.githooks/pre-commit`, like lume-backlog's. No hook tool.
- It checks the whole repo, with the commands CI runs, not only the staged files.
- It only refuses: it never changes or stages a file.

Integration branch: chore/pre-commit-hooks

Docs to update: lume-cli `README.md`, the setup line on `core.hooksPath`, and `docs/conventions.md` where it lists the checks.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A commit with a staged file that is not formatted is refused, and the message names the file
- [ ] #2 A commit with a staged file that fails lint is refused, and the message names the file and the rule
- [ ] #3 A commit that leaves a type error is refused, and the message shows the error
- [ ] #4 A commit that leaves a unit test failing is refused, and the message names the test
- [ ] #5 A commit that passes goes through, and the hook runs the same configuration CI runs, so it passes those CI steps
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. `.githooks/pre-commit`, a plain executable script like `lume-backlog`'s, that runs `pnpm check`: the script CI's `check` job runs after the build (`format:check`, `lint`, `typecheck`, `test`), over the whole repo. It writes and stages nothing.
2. `README.md`: the setup line on `core.hooksPath` says what both hooks do.
3. `docs/conventions.md`: the `check` row of the CI table names the hook, as the `commitlint` row names `commit-msg`.
4. Verify each acceptance criterion with real commits in a throwaway clone: one per kind of failure, and one that passes.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
None yet.
<!-- SECTION:NOTES:END -->
