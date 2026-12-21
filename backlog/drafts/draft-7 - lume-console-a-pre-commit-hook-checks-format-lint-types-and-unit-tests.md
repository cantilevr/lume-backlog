---
id: DRAFT-7
title: 'lume-console: a pre-commit hook checks format, lint, types and unit tests'
status: Draft
assignee: []
created_date: '2026-12-21T03:10:23Z'
updated_date: '2026-12-21T03:14:03Z'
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

Open questions (the same across repos, settle once):
- Plain script in `.githooks/pre-commit`, like lume-backlog's, or a tool (lefthook, lint-staged)?
- Format and lint only the staged files, or the whole repo? (Typecheck and tests run on the whole project either way.)
- Refuse only, or fix (format) and re-stage?

Not part of Cellar: Agents: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

Docs to update: lume-console `README.md`, the setup line on `core.hooksPath`, and `docs/conventions.md` where it lists the checks.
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
