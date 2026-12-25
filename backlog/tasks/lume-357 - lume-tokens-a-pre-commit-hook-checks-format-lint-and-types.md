---
id: LUME-357
title: 'lume-tokens: a pre-commit hook checks format, lint and types'
status: Done
assignee: []
created_date: '2026-12-21T03:10:23Z'
updated_date: '2026-12-25T19:11:00Z'
labels: []
dependencies: []
type: chore
project: lume-tokens
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Locally, lume-tokens runs only `.githooks/commit-msg` (commitlint). A format, lint, type or unit test failure is found by CI after the push, which costs a round trip and a fix-up commit. A `pre-commit` hook in `.githooks/`, which `core.hooksPath` already points at, catches it before the commit exists.

It runs what CI's check runs short of the build and the end-to-end tests: `pnpm format:check` (Prettier), `pnpm lint` (ESLint), `pnpm typecheck`; it has no unit tests. Timed on 2026-12-21, a full run takes about 1 second, cheap enough for every commit. The Playwright end-to-end tests need Docker and lume-api's image, so they stay in CI.

How it works, the same in every repo:
- A plain script, `.githooks/pre-commit`, like lume-backlog's. No hook tool.
- It checks the whole repo, with the commands CI runs, not only the staged files.
- It only refuses: it never changes or stages a file.

Integration branch: chore/pre-commit-hooks

Docs to update: lume-tokens `README.md`, the setup line on `core.hooksPath`, and `docs/conventions.md` where it lists the checks.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A commit with a staged file that is not formatted is refused, and the message names the file
- [x] #2 A commit with a staged file that fails lint is refused, and the message names the file and the rule
- [x] #3 A commit that leaves a type error is refused, and the message shows the error
- [x] #4 A commit that passes goes through, and the hook runs the same configuration CI runs, so it passes those CI steps
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `.githooks/pre-commit`: a plain executable bash script that runs `pnpm format:check`, `pnpm lint` and `pnpm typecheck` on the whole repo as the commit would hold it (the index, exported to a temporary folder that is removed after), the same scripts `check.yml` runs, and stops at the first that fails. It changes and stages nothing: pnpm is told to fail, not install, when the installed dependencies are out of date.
- `README.md`: the setup line on `core.hooksPath` says the hook checks format, lint and types before every commit.
- `docs/README.md`: "Checks and releases" says the hook runs the same checks locally. The task names `docs/conventions.md`, which this repo does not have; `docs/README.md` is where it lists its checks.
- Verify each criterion by making real commits in a scratch clone: one unformatted, one failing lint, one with a type error, one clean.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- By default `pnpm <script>` installs out-of-date dependencies first, and that rewrote `pnpm-lock.yaml` in a test. The hook sets `pnpm_config_verify_deps_before_run=error`, so it refuses the commit and says to run `pnpm install`.
- It checks the staged content, not the working tree, as agreed with the user in review: otherwise a file refused, formatted and committed again without `git add` went through unformatted. A local file git ignores can't block a commit either. lume-infra's hook does the same; lume-cli's checks the working tree.
- Dependencies are checked in the real tree first; the copy links its `node_modules`, and pnpm would refuse the copy as a different workspace, so the check is off there.
- `docs/conventions.md`, named in the task, does not exist in this repo; the checks are listed in `docs/README.md`, so that is updated.
- The dependency check reads the real tree: `package.json` staged with its updated `pnpm-lock.yaml` left unstaged is expected to pass the hook and fail CI's install.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-tokens/pull/11
<!-- SECTION:FINAL_SUMMARY:END -->
