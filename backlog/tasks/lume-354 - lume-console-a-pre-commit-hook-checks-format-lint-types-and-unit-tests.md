---
id: LUME-354
title: 'lume-console: a pre-commit hook checks format, lint, types and unit tests'
status: Done
assignee: []
created_date: '2026-12-21T03:10:23Z'
updated_date: '2026-12-25T23:01:00Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Locally, lume-console runs only `.githooks/commit-msg` (commitlint). A format, lint, type or unit test failure is found by CI after the push, which costs a round trip and a fix-up commit. A `pre-commit` hook in `.githooks/`, which `core.hooksPath` already points at, catches it before the commit exists.

It runs what CI's check runs short of the build and the end-to-end tests: `pnpm format:check` (Prettier), `pnpm lint` (ESLint), `pnpm typecheck`, `pnpm test` (Vitest). Timed on 2026-12-21, a full run takes about 18 seconds (typecheck 3s, tests 15s), cheap enough for every commit. The Playwright end-to-end tests need Docker and lume-api's image, so they stay in CI.

How it works, the same in every repo:
- A plain script, `.githooks/pre-commit`, like lume-backlog's. No hook tool.
- It checks the whole repo, with the commands CI runs, not only the staged files.
- It only refuses: it never changes or stages a file.

Integration branch: chore/pre-commit-hooks

Docs to update: lume-console `README.md`, the setup line on `core.hooksPath`, and `docs/conventions.md` where it lists the checks.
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
- `.githooks/pre-commit`, as lume-cellar's (LUME-355): it runs `pnpm format:check`, `pnpm lint`, `pnpm typecheck` and `pnpm test`, the commands `check.yml` runs, with `CI=true`, and refuses the commit when one fails.
- It checks the whole repo as the commit would hold it: the tree git would write from the index, extracted to a temporary folder that is removed after. Against the working tree, a file staged unformatted and then fixed without staging it again would pass, and be committed.
- It refuses when the installed dependencies are out of date, instead of letting pnpm install them, which can rewrite `pnpm-lock.yaml`.
- `README.md`'s setup line and `docs/conventions.md`'s CI section describe the hook.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The script is lume-cellar's, unchanged.
- The hook takes 28 to 44 seconds on macOS, not the 18 the task measured. On a very busy machine (load average 76, seen once in review) Vitest's workers timed out and a good commit was refused; it passed once the load dropped. A refusal stops at the first check that fails.
- The browser tests in `test/ui/` run from the copy as they do in the repo.
- The copy links to the repo's `node_modules`, where `tsc -b` keeps its build info, so the hook writes there. Checked that this doesn't mislead a later `pnpm typecheck`: after the hook passed with a type error left unstaged (in a new file, in an edited one, and with another file staged), `pnpm typecheck` still reported it.
- A `package.json` staged without its updated `pnpm-lock.yaml` passes the hook when the working tree's own are in step, since dependencies are checked there; CI's `--frozen-lockfile` install refuses it, as in lume-cellar.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/91
<!-- SECTION:FINAL_SUMMARY:END -->
