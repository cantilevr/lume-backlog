---
id: LUME-359
title: >-
  lume-api: a pre-commit hook compiles, checks format and lint, and runs the
  cheap tests
status: To Do
assignee: []
created_date: '2026-12-21T03:10:23Z'
updated_date: '2026-12-24T01:52:06Z'
labels: []
dependencies:
  - LUME-353
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Locally, lume-api runs only `.githooks/commit-msg` (commitlint). A format, lint, compile or test failure is found by CI after the push, which costs a round trip and a fix-up commit. A `pre-commit` hook in `.githooks/`, which `core.hooksPath` already points at, catches it before the commit exists.

It compiles the code and the tests, checks format (Spotless) and lint (detekt), runs `pnpm --dir emails check` and `pnpm --dir clients check`, and runs the cheap tests: the domain and architecture tests, which LUME-353 separates from the slow ones. The slow tests (use case, web, adapter, database: a Spring context with Postgres from Testcontainers, WireMock, S3Mock or Mailpit) stay in CI, whose `check` job takes about 6.5 minutes.

How it works, the same in every repo:
- A plain script, `.githooks/pre-commit`, like lume-backlog's. No hook tool.
- It checks the whole repo, with the commands CI runs, not only the staged files.
- It only refuses: it never changes or stages a file.

In lume-api:
- It runs everything above on every commit, `emails/` and `clients/` included. Timed on 2026-12-24 with the Gradle daemon warm: compile, format and lint take 1 second when nothing changed and 46 seconds when all of it runs again, the architecture tests 5, `emails/` 1 and `clients/` 3.
- The slow tests run only in CI. There is no `pre-push` hook.

Integration branch: chore/pre-commit-hooks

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
