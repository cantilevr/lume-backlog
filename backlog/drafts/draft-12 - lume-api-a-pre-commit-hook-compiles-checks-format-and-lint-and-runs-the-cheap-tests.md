---
id: DRAFT-12
title: >-
  lume-api: a pre-commit hook compiles, checks format and lint, and runs the
  cheap tests
status: Draft
assignee: []
created_date: '2026-12-21T03:10:23Z'
updated_date: '2026-12-21T03:18:58Z'
labels: []
dependencies:
  - DRAFT-16
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Locally, lume-api runs only `.githooks/commit-msg` (commitlint). A format, lint, compile or test failure is found by CI after the push, which costs a round trip and a fix-up commit. A `pre-commit` hook in `.githooks/`, which `core.hooksPath` already points at, catches it before the commit exists.

It compiles the code and the tests, checks format (Spotless) and lint (detekt), runs `pnpm --dir emails check` and `pnpm --dir clients check`, and runs the cheap tests: the domain and architecture tests, which DRAFT-16 separates from the slow ones. The slow tests (use case, web, adapter, database: a Spring context with Postgres from Testcontainers, WireMock, S3Mock or Mailpit) stay in CI, whose `check` job takes about 6½ minutes.

Open questions (the same across repos, settle once):
- Plain script in `.githooks/pre-commit`, like lume-backlog's, or a tool (lefthook, lint-staged)?
- Format and lint only the staged files, or the whole project?
- Refuse only, or fix (format, `spotlessApply`) and re-stage?

Open questions for lume-api:
- Gradle starts slowly: what does a commit cost with the daemon warm, and is that acceptable?
- Do `emails/` and `clients/` get their checks only when their files are staged?
- Do the slow tests also run in a `pre-push` hook, or only in CI?

Not part of Cellar: Agents: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

Docs to update: lume-api `README.md`, the setup line on `core.hooksPath`, and `docs/conventions.md` where it lists the checks.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A commit with a staged Kotlin file that is not formatted is refused, and the message names the file
- [ ] #2 A commit with a staged Kotlin file that fails detekt is refused, and the message names the file and the rule
- [ ] #3 A commit that leaves the code or the tests not compiling is refused, and the message shows the error
- [ ] #4 A commit that leaves a domain or architecture test failing is refused, and the message names the test; no Spring context or container starts
- [ ] #5 A commit with a staged file in emails/ or clients/ that fails its check is refused; a commit that passes goes through
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
