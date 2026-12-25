---
id: LUME-355
title: 'lume-cellar: a pre-commit hook checks format, lint, types and unit tests'
status: Done
assignee: []
created_date: '2026-12-21T03:10:23Z'
updated_date: '2026-12-25T19:35:00Z'
labels:
  - cellar
dependencies: []
type: chore
project: lume-cellar
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Locally, lume-cellar runs only `.githooks/commit-msg` (commitlint). A format, lint, type or unit test failure is found by CI after the push, which costs a round trip and a fix-up commit. A `pre-commit` hook in `.githooks/`, which `core.hooksPath` already points at, catches it before the commit exists.

It runs what CI's check runs short of the build and the end-to-end tests: `pnpm format:check` (Prettier), `pnpm lint` (ESLint), `pnpm typecheck` (`next typegen` first), `pnpm test` (Vitest). Timed on 2026-12-21, a full run takes about 4 seconds, cheap enough for every commit. The Playwright end-to-end tests need Docker and lume-api's image, so they stay in CI.

How it works, the same in every repo:
- A plain script, `.githooks/pre-commit`, like lume-backlog's. No hook tool.
- It checks the whole repo, with the commands CI runs, not only the staged files.
- It only refuses: it never changes or stages a file.

Integration branch: chore/pre-commit-hooks

Docs to update: lume-cellar `README.md`, the setup line on `core.hooksPath`, and `docs/conventions.md` where it lists the checks.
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
- `.githooks/pre-commit`, as lume-site's (LUME-356): it runs `pnpm format:check`, `pnpm lint`, `pnpm typecheck` and `pnpm test`, the commands `check.yml` runs, and refuses the commit when one fails.
- It checks the whole repo as the commit would hold it: the tree git would write from the index, extracted to a temporary folder that is removed after. Against the working tree, a file staged unformatted and then fixed without staging it again would pass, and be committed.
- It refuses when the installed dependencies are out of date, instead of letting pnpm install them, which can rewrite `pnpm-lock.yaml`.
- `README.md`'s setup line and `docs/conventions.md`'s CI section describe the hook.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- A commit takes about 17 seconds on macOS, not the 4 the task measured, on a machine busy with other work. In sequence: format 1.6s, lint 6.3s, types 4.1s, tests 5.7s. A refusal stops at the first check that fails.
- All four at once took 11.4 seconds. They stay in sequence, as in CI and lume-site: `next typegen` writes files the type-aware lint rules can read, so running both together could change lint's result.
- The copy links to the repo's `node_modules`, so pnpm's own dependency check is off inside it, as in lume-site, and runs in the repo first.
- `next typegen` writes `.next` and `next-env.d.ts` in the copy, so the repo's own are left alone.
- A `package.json` staged without its updated `pnpm-lock.yaml` passes the hook, since dependencies are checked in the working tree; CI's `--frozen-lockfile` install refuses it. Left to CI, as in lume-site.
- Two differences from lume-site's hook, both found in review:
  - It sets `CI=true`, so Vitest refuses a stray `it.only`, as it does in CI. Without it, the focused file's other tests were skipped and the commit went through.
  - It extracts `git write-tree`'s tree instead of using `git checkout-index`, which wrote a file added with `git add -N` as an empty one, and so refused a commit that doesn't hold it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/49
<!-- SECTION:FINAL_SUMMARY:END -->
