---
id: LUME-358
title: 'lume-cli: a pre-commit hook checks format, lint, types and unit tests'
status: Done
assignee: []
created_date: '2026-12-21T03:10:23Z'
updated_date: '2026-12-25T19:09:00Z'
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
- [x] #1 A commit with a staged file that is not formatted is refused, and the message names the file
- [x] #2 A commit with a staged file that fails lint is refused, and the message names the file and the rule
- [x] #3 A commit that leaves a type error is refused, and the message shows the error
- [x] #4 A commit that leaves a unit test failing is refused, and the message names the test
- [x] #5 A commit that passes goes through, and the hook runs the same configuration CI runs, so it passes those CI steps
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. `.githooks/pre-commit`, a plain executable script like `lume-backlog`'s, that runs `pnpm check`, refusing instead of installing when packages are stale: the script CI's `check` job runs after the build (`format:check`, `lint`, `typecheck`, `test`), over the whole repo. It writes and stages nothing.
2. `README.md`: the setup line on `core.hooksPath` says what both hooks do.
3. `docs/conventions.md`: the `check` row of the CI table names the hook, as the `commitlint` row names `commit-msg`.
4. Verify each acceptance criterion with real commits in a throwaway clone: one per kind of failure, and one that passes.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The checks read the working tree, not the index, as "checks the whole repo" implies: with a partly staged file or an unstaged fix, the hook judges what is on disk. CI judges the commit. So a fix made but not staged lets the broken version through to CI. Agreed with the user: accepted, since refusing unstaged changes would block partial commits.
- `pnpm check` stops at the first check that fails, so a commit with several kinds of failure shows them one at a time, as CI does.
- A full run takes about 4 seconds here, not the task's 1 second; still cheap enough for every commit.
- pnpm by default installs before running a script when `package.json` and the installed packages differ, which would rewrite `pnpm-lock.yaml` from inside the hook. `--config.verify-deps-before-run=error` makes it refuse and say to run `pnpm install` instead. Checked by committing a `package.json` with a dependency removed: refused, nothing changed.
- The hook has no automated test: it is configuration, so it was checked with real commits.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/19
<!-- SECTION:FINAL_SUMMARY:END -->
