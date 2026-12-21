---
id: DRAFT-12
title: 'lume-api: a pre-commit hook checks format and lint'
status: Draft
assignee: []
created_date: '2026-12-21T03:10:23Z'
updated_date: '2026-12-21T03:10:55Z'
labels: []
dependencies: []
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Locally, lume-api runs only `.githooks/commit-msg` (commitlint). A formatting or lint slip is found by CI after the push, which costs a round trip and a fix-up commit. A `pre-commit` hook in `.githooks/`, which `core.hooksPath` already points at, catches it before the commit exists.

What CI checks that a hook could run: Spotless and detekt inside `./gradlew check`; `pnpm --dir emails check` and `pnpm --dir clients check`.

Open questions (the same across repos, settle once):
- Plain script in `.githooks/pre-commit`, like lume-backlog's, or a tool (lefthook, lint-staged)?
- Only the staged files, or the whole repo?
- Refuse only, or fix (format) and re-stage?
- Typecheck too, or only format and lint? Tests stay in CI.
- Gradle starts slowly: is `spotlessCheck` and `detekt` on each commit fast enough, or only on staged Kotlin files (ktlint directly), and do `emails/` and `clients/` get their checks only when their files are staged?

Not part of Cellar: Agents: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

Docs to update: lume-api `README.md`, the setup line on `core.hooksPath`, and `docs/conventions.md` where it lists the checks.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A commit with a staged Kotlin file that is not formatted is refused, and the message names the file
- [ ] #2 A commit with a staged Kotlin file that fails detekt is refused, and the message names the file and the rule
- [ ] #3 A commit with a staged file in emails/ or clients/ that fails its format or lint check is refused
- [ ] #4 A commit whose staged files pass goes through
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
