---
id: DRAFT-8
title: 'lume-cellar: a pre-commit hook checks format and lint'
status: Draft
assignee: []
created_date: '2026-12-21T03:10:23Z'
updated_date: '2026-12-21T03:10:23Z'
labels:
  - cellar
dependencies: []
type: chore
project: lume-cellar
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Locally, lume-cellar runs only `.githooks/commit-msg` (commitlint). A formatting or lint slip is found by CI after the push, which costs a round trip and a fix-up commit. A `pre-commit` hook in `.githooks/`, which `core.hooksPath` already points at, catches it before the commit exists.

What CI checks that a hook could run: `pnpm format:check` (Prettier), `pnpm lint` (ESLint), `pnpm typecheck` (which runs `next typegen` first).

Open questions (the same across repos, settle once):
- Plain script in `.githooks/pre-commit`, like lume-backlog's, or a tool (lefthook, lint-staged)?
- Only the staged files, or the whole repo?
- Refuse only, or fix (format) and re-stage?
- Typecheck too, or only format and lint? Tests stay in CI.

Not part of Cellar: Agents: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

Docs to update: lume-cellar `README.md`, the setup line on `core.hooksPath`, and `docs/conventions.md` where it lists the checks.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A commit with a staged file that is not formatted is refused, and the message names the file
- [ ] #2 A commit with a staged file that fails lint is refused, and the message names the file and the rule
- [ ] #3 A commit whose staged files pass goes through, and a commit with no files the checks cover is not slowed by them
- [ ] #4 The hook runs the same format and lint configuration CI runs, so a commit it lets through passes those CI steps
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
